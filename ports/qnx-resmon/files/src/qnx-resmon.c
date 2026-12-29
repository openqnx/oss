/*
 * qnx-resmon: CPU and memory use of a QNX 8.0 system -- as a whole, per CPU
 * core, per process and per thread.
 *
 * Copyright 2026 The openqnx/oss authors
 * SPDX-License-Identifier: Apache-2.0
 *
 * Where the numbers come from:
 *   core        run time of the kernel's idle threads (process 1, thread N+1
 *               for CPU N): what a core did not spend there, it was busy
 *   process     DCMD_PROC_INFO: user + system time, which includes threads
 *               that have ended; DCMD_PROC_ASINFO: resident and private memory
 *   thread      DCMD_PROC_TIDSTATUS: run time, state, priority, last CPU, stack
 *   stack       /proc/PID/pmap: the part of the stack that has memory behind it
 *   system RAM  /proc/vm/stats, else the size of /proc (free) and sysconf()
 *
 * Threads share their process's memory. The stack is the only memory that
 * belongs to one thread, so that is what is shown for a thread.
 */
#include <ctype.h>
#include <devctl.h>
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <poll.h>
#include <signal.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/neutrino.h>
#include <sys/procfs.h>
#include <sys/stat.h>
#include <sys/states.h>
#include <sys/syspage.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

#define VERSION "1.0"
#define UNKNOWN UINT64_MAX	/* a value QNX did not give us */

struct thread {
	int pid, tid, prio, cpu, state;
	uint64_t start, time;	/* ns */
	double pct;		/* of one core */
	uint64_t stk_base, stk_size, stk_used;
	char name[48];
};

struct proc {
	int pid, ppid, nthreads;
	uint64_t start, time;
	double pct;
	uint64_t rss, priv, stack;
	size_t first, count;	/* its threads in snap.t */
	char name[64];
};

struct snap {
	uint64_t when;
	struct proc *p;
	size_t np, ap;
	struct thread *t;
	size_t nt, at;
	uint64_t *idle, *idle_when;
	double *core;		/* % busy */
	double total;
	uint64_t mem_total, mem_free, mem_kernel, mem_cache, mem_shared, mem_reserved;
};

static int ncpu;
static int opt_threads, opt_json, opt_batch, opt_all;
static int opt_pid = -1;
static char opt_sort = 'c';
static const char *progname;
static volatile sig_atomic_t stop_now, resized;

static void die(const char *fmt, ...)
{
	va_list ap;

	fprintf(stderr, "%s: ", progname);
	va_start(ap, fmt);
	vfprintf(stderr, fmt, ap);
	va_end(ap);
	fputc('\n', stderr);
	exit(1);
}

static void *grow(void *old, size_t *have, size_t need, size_t size)
{
	if (need <= *have)
		return old;
	*have = need < 64 ? 64 : need * 2;
	old = realloc(old, *have * size);
	if (!old)
		die("out of memory");
	return old;
}

static uint64_t now_ns(void)
{
	struct timespec ts;

	clock_gettime(CLOCK_MONOTONIC, &ts);
	return ts.tv_sec * 1000000000ULL + ts.tv_nsec;
}

static ssize_t read_file(const char *path, char *buf, size_t size)
{
	int fd = open(path, O_RDONLY);
	size_t len = 0;
	ssize_t n;

	if (fd == -1)
		return -1;
	while (len < size - 1 && (n = read(fd, buf + len, size - 1 - len)) > 0)
		len += n;
	close(fd);
	buf[len] = '\0';
	return len;
}

/* ---- sampling ---- */

static uint64_t vmstat_pages(const char *text, const char *key)
{
	size_t n = strlen(key);
	const char *p = text;

	while (p && *p) {
		if (strncmp(p, key, n) == 0 && p[n] == '=')
			return strtoull(p + n + 1, NULL, 0) * sysconf(_SC_PAGESIZE);
		p = strchr(p, '\n');
		if (p)
			p++;
	}
	return UNKNOWN;
}

static void sample_memory(struct snap *s)
{
	char buf[4096];
	struct stat st;
	uint64_t obj, shm;

	if (read_file("/proc/vm/stats", buf, sizeof(buf)) <= 0)
		buf[0] = '\0';
	s->mem_total = vmstat_pages(buf, "page_count");
	s->mem_free = vmstat_pages(buf, "pages_free");
	s->mem_kernel = vmstat_pages(buf, "pages_kernel");
	s->mem_reserved = vmstat_pages(buf, "pages_reserved");
	obj = vmstat_pages(buf, "cache_object");
	shm = vmstat_pages(buf, "cache_shmem");
	s->mem_cache = obj;
	s->mem_shared = shm;
	if (s->mem_total == UNKNOWN) {
		long n = sysconf(_SC_PHYS_PAGES);
		if (n > 0)
			s->mem_total = (uint64_t)n * sysconf(_SC_PAGESIZE);
	}
	/* the size of /proc is the amount of free memory */
	if (s->mem_free == UNKNOWN && stat("/proc", &st) == 0)
		s->mem_free = st.st_size;
}

static void sample_cores(struct snap *s)
{
	int i;

	for (i = 0; i < ncpu; i++) {
		struct timespec ts;
		clockid_t id = ClockId(1, i + 1);

		if (id == (clockid_t)-1 || clock_gettime(id, &ts) != 0)
			die("cannot read the idle time of CPU %d: %s", i, strerror(errno));
		s->idle[i] = ts.tv_sec * 1000000000ULL + ts.tv_nsec;
		s->idle_when[i] = now_ns();
	}
}

static void proc_name(int pid, char *out, size_t size)
{
	char path[64], buf[1024];
	const char *base;

	snprintf(path, sizeof(path), "/proc/%d/exefile", pid);
	if (read_file(path, buf, sizeof(buf)) <= 0 || !buf[0]) {
		snprintf(path, sizeof(path), "/proc/%d/cmdline", pid);
		if (read_file(path, buf, sizeof(buf)) <= 0 || !buf[0])
			strcpy(buf, "?");
	}
	base = strrchr(buf, '/');
	base = base && base[1] ? base + 1 : buf;
	snprintf(out, size, "%s", base);
}

static void thread_name(int fd, struct thread *t)
{
	procfs_threadctl ctl;
	struct _thread_name *tn = (struct _thread_name *)ctl.data;

	memset(&ctl, 0, sizeof(ctl));
	ctl.tid = t->tid;
	ctl.cmd = _NTO_TCTL_NAME;
	tn->new_name_len = -1;		/* only read it */
	tn->name_buf_len = sizeof(ctl.data) - sizeof(*tn) - 1;
	if (devctl(fd, DCMD_PROC_THREADCTL, &ctl, sizeof(ctl), NULL) == EOK)
		snprintf(t->name, sizeof(t->name), "%s", tn->name_buf);
}

/* Fill in the committed stack of threads [first, first + count). Only the
 * owner of a process and root may read its pmap; it stays UNKNOWN else. */
static void sample_stacks(struct snap *s, struct proc *p)
{
	char path[64], line[2048];
	size_t i;
	FILE *f;

	snprintf(path, sizeof(path), "/proc/%d/pmap", p->pid);
	f = fopen(path, "r");
	if (!f)
		return;
	p->stack = 0;
	while (fgets(line, sizeof(line), f)) {
		uint64_t va, size;

		if (sscanf(line, "%" SCNx64 ",%" SCNx64, &va, &size) != 2 || !strstr(line, "{stack}"))
			continue;
		p->stack += size;
		for (i = p->first; i < p->first + p->count; i++) {
			struct thread *t = &s->t[i];

			/* the mapping may start above stk_base: the guard page
			 * and memory not used yet lie below it */
			if (t->stk_size && va >= t->stk_base && va < t->stk_base + t->stk_size) {
				t->stk_used = (t->stk_used == UNKNOWN ? 0 : t->stk_used) + size;
				break;
			}
		}
	}
	fclose(f);
}

static void sample_proc(struct snap *s, int pid)
{
	char path[64];
	procfs_info info;
	procfs_asinfo as;
	struct proc *p;
	int fd, tid;
	uint64_t busy = 0;

	snprintf(path, sizeof(path), "/proc/%d/ctl", pid);
	fd = open(path, O_RDONLY);
	if (fd == -1)
		return;		/* gone since readdir() */
	memset(&info, 0, sizeof(info));
	if (devctl(fd, DCMD_PROC_INFO, &info, sizeof(info), NULL) != EOK) {
		close(fd);
		return;
	}
	s->p = grow(s->p, &s->ap, s->np + 1, sizeof(*s->p));
	p = &s->p[s->np++];
	memset(p, 0, sizeof(*p));
	p->pid = pid;
	p->ppid = info.parent;
	p->nthreads = info.num_threads;
	p->start = info.start_time;
	p->time = info.utime + info.stime;
	p->rss = p->priv = p->stack = UNKNOWN;
	p->first = s->nt;
	proc_name(pid, p->name, sizeof(p->name));

	memset(&as, 0, sizeof(as));
	if (devctl(fd, DCMD_PROC_ASINFO, &as, sizeof(as), NULL) == EOK) {
		p->rss = as.rss;
		p->priv = as.map_private;
	}

	/* The kernel's own time has the idle threads in it, so add up its other
	 * threads; for the rest threads are only read when they are shown. */
	for (tid = 1; pid == 1 || opt_threads; tid++) {
		procfs_status st;
		struct thread *t;

		memset(&st, 0, sizeof(st));
		st.tid = tid;	/* gives the first thread with this tid or a higher one */
		if (devctl(fd, DCMD_PROC_TIDSTATUS, &st, sizeof(st), NULL) != EOK || st.tid < tid)
			break;
		tid = st.tid;
		if (pid == 1 && tid <= ncpu)
			continue;
		busy += st.sutime;
		if (!opt_threads)
			continue;
		s->t = grow(s->t, &s->at, s->nt + 1, sizeof(*s->t));
		t = &s->t[s->nt++];
		memset(t, 0, sizeof(*t));
		t->pid = pid;
		t->tid = tid;
		t->prio = st.priority;
		t->cpu = st.last_cpu < ncpu ? st.last_cpu : -1;
		t->state = st.state;
		t->start = st.start_time;
		t->time = st.sutime;
		t->stk_base = st.stkbase;
		t->stk_size = st.stksize;
		t->stk_used = UNKNOWN;
		thread_name(fd, t);
		p->count++;
	}
	if (pid == 1) {
		p->time = busy;
		p->nthreads -= p->nthreads > ncpu ? ncpu : 0;
	}
	close(fd);
	if (pid != 1)	/* the kernel's stacks are not in its pmap */
		sample_stacks(s, p);
}

static void sample(struct snap *s)
{
	DIR *dir;
	struct dirent *de;

	s->np = s->nt = 0;
	sample_memory(s);
	sample_cores(s);
	s->when = now_ns();
	if (opt_pid != -1) {
		sample_proc(s, opt_pid);
		return;
	}
	dir = opendir("/proc");
	if (!dir)
		die("cannot open /proc: %s", strerror(errno));
	while ((de = readdir(dir)) != NULL)
		if (isdigit((unsigned char)de->d_name[0]))
			sample_proc(s, atoi(de->d_name));
	closedir(dir);
}

static double percent(uint64_t part, uint64_t whole)
{
	double v = whole ? 100.0 * part / whole : 0;

	return v < 0 ? 0 : v;
}

/* Turn the difference between two samples into percentages. */
static void compare(const struct snap *a, struct snap *b)
{
	uint64_t dt = b->when - a->when;
	size_t i, j;
	int c;

	b->total = 0;
	for (c = 0; c < ncpu; c++) {
		uint64_t idle = b->idle[c] - a->idle[c];
		uint64_t d = b->idle_when[c] - a->idle_when[c];

		b->core[c] = idle >= d ? 0 : percent(d - idle, d);
		b->total += b->core[c] / ncpu;
	}
	/* one that was not there before has used all its time since */
	for (i = 0; i < b->np; i++) {
		struct proc *p = &b->p[i];
		uint64_t before = 0;

		for (j = 0; j < a->np; j++)
			if (a->p[j].pid == p->pid && a->p[j].start == p->start) {
				before = a->p[j].time;
				break;
			}
		p->pct = p->time > before ? percent(p->time - before, dt) : 0;
	}
	for (i = 0; i < b->nt; i++) {
		struct thread *t = &b->t[i];
		uint64_t before = 0;

		/* both lists are in /proc order, so start at the same place */
		for (j = 0; j < a->nt; j++) {
			const struct thread *o = &a->t[(i + j) % a->nt];
			if (o->pid == t->pid && o->tid == t->tid && o->start == t->start) {
				before = o->time;
				break;
			}
		}
		t->pct = t->time > before ? percent(t->time - before, dt) : 0;
	}
}

/* ---- output ---- */

static int by_pid(const void *a, const void *b)
{
	const struct proc *x = a, *y = b;

	return (x->pid > y->pid) - (x->pid < y->pid);
}

static int by_cpu(const void *a, const void *b)
{
	const struct proc *x = a, *y = b;

	return x->pct != y->pct ? (x->pct < y->pct) - (x->pct > y->pct) : by_pid(a, b);
}

static int by_mem(const void *a, const void *b)
{
	const struct proc *x = a, *y = b;
	uint64_t m = x->rss == UNKNOWN ? 0 : x->rss, n = y->rss == UNKNOWN ? 0 : y->rss;

	return m != n ? (m < n) - (m > n) : by_pid(a, b);
}

static int thread_by_cpu(const void *a, const void *b)
{
	const struct thread *x = a, *y = b;

	return x->pct != y->pct ? (x->pct < y->pct) - (x->pct > y->pct) : x->tid - y->tid;
}

static const char *state_name(int st)
{
	static const char *const names[] = {
		[STATE_DEAD] = "DEAD", [STATE_RUNNING] = "RUNNING", [STATE_READY] = "READY",
		[STATE_STOPPED] = "STOPPED", [STATE_SEND] = "SEND", [STATE_RECEIVE] = "RECEIVE",
		[STATE_REPLY] = "REPLY", [STATE_MQ_SEND] = "MQ_SEND", [STATE_MQ_RECEIVE] = "MQ_RECEIVE",
		[STATE_WAITPAGE] = "WAITPAGE", [STATE_SIGSUSPEND] = "SIGSUSPEND",
		[STATE_SIGWAITINFO] = "SIGWAITINFO", [STATE_NANOSLEEP] = "NANOSLEEP",
		[STATE_MUTEX] = "MUTEX", [STATE_CONDVAR] = "CONDVAR", [STATE_JOIN] = "JOIN",
		[STATE_INTR] = "INTR", [STATE_SEM] = "SEM", [STATE_WAITCTX] = "WAITCTX",
		[STATE_RWLOCK_READ] = "RWLOCK_READ", [STATE_RWLOCK_WRITE] = "RWLOCK_WRITE",
		[STATE_BARRIER] = "BARRIER", [STATE_PIPE] = "PIPE", [STATE_CREATE] = "CREATE",
		[STATE_DESTROY] = "DESTROY", [STATE_MUON_MUTEX] = "MUON_MUTEX",
		[STATE_TRACEBUFFER] = "TRACEBUFFER", [STATE_INTR_ATTACH_EV] = "INTR_ATTACH",
		[STATE_TIMER_DELEGATE] = "TIMER", [STATE_SEND_NOTIFY] = "SEND_NOTIFY",
	};

	if (st < 0 || st >= (int)(sizeof(names) / sizeof(names[0])) || !names[st])
		return "?";
	return names[st];
}

/* "79.0M"; up to four texts can be in use at once */
static const char *human(uint64_t v)
{
	static char bufs[4][16];
	static int n;
	char *b = bufs[n++ % 4];

	if (v == UNKNOWN)
		snprintf(b, 16, "-");
	else if (v >= 10ULL << 30)
		snprintf(b, 16, "%.1fG", v / (double)(1ULL << 30));
	else if (v >= 1ULL << 30)
		snprintf(b, 16, "%.2fG", v / (double)(1ULL << 30));
	else if (v >= 1ULL << 20)
		snprintf(b, 16, "%.1fM", v / (double)(1ULL << 20));
	else
		snprintf(b, 16, "%" PRIu64 "K", v >> 10);
	return b;
}

/* Lines are cut to the window in the live view, where one too many would
 * scroll the header away. */
static int out_rows, out_cols;	/* 0: no limit */
static int out_used;

static int line(const char *fmt, ...)
{
	char buf[1024];
	va_list ap;

	if (out_rows && out_used >= out_rows)
		return 0;
	va_start(ap, fmt);
	vsnprintf(buf, sizeof(buf), fmt, ap);
	va_end(ap);
	if (out_cols && (int)strlen(buf) > out_cols)
		buf[out_cols] = '\0';
	if (out_rows)
		printf("%s%s\033[K", out_used ? "\r\n" : "", buf);
	else
		puts(buf);
	out_used++;
	return 1;
}

static void bar(char *out, int width, double pct)
{
	int n = (int)(pct * width / 100 + 0.5), i;

	for (i = 0; i < width; i++)
		out[i] = i < n ? '|' : ' ';
	out[width] = '\0';
}

static void print_text(struct snap *s)
{
	char b[64];
	uint64_t used = s->mem_total != UNKNOWN && s->mem_free != UNKNOWN && s->mem_total > s->mem_free
		? s->mem_total - s->mem_free : UNKNOWN;
	double used_pct = used == UNKNOWN ? 0 : percent(used, s->mem_total);
	size_t i, j;
	int c;

	bar(b, 30, s->total);
	line("CPU total  [%s] %5.1f%%   %d cores", b, s->total, ncpu);
	for (c = 0; c < ncpu; c++) {
		bar(b, 30, s->core[c]);
		line("CPU core %-2d[%s] %5.1f%%", c, b, s->core[c]);
	}
	bar(b, 30, used_pct);
	line("Memory     [%s] %5.1f%%   total %s  used %s  free %s", b, used_pct,
	     human(s->mem_total), human(used), human(s->mem_free));
	line("           kernel %s  file cache %s  shared memory %s  reserved %s",
	     human(s->mem_kernel), human(s->mem_cache), human(s->mem_shared), human(s->mem_reserved));
	line("%s", "");
	if (opt_threads)
		line("%10s %4s %6s %8s %8s %9s  %4s %3s %-12s %s",
		     "PID", "TID", "CPU%", "RSS", "PRIVATE", "STACK", "PRIO", "CPU", "STATE", "NAME");
	else
		line("%10s %4s %6s %8s %8s %9s  %s", "PID", "THR", "CPU%", "RSS", "PRIVATE", "STACK", "NAME");
	for (i = 0; i < s->np; i++) {
		struct proc *p = &s->p[i];

		if (opt_threads) {
			if (!line("%10d %4s %6.1f %8s %8s %9s  %4s %3s %-12s %s", p->pid, "*", p->pct,
				  human(p->rss), human(p->priv), human(p->stack), "", "", "", p->name))
				break;
			qsort(s->t + p->first, p->count, sizeof(*s->t), thread_by_cpu);
			for (j = p->first; j < p->first + p->count; j++) {
				struct thread *t = &s->t[j];
				char cpu[8], stk[32];

				if (!opt_all && opt_pid == -1 && t->pct < 0.05)
					continue;
				snprintf(cpu, sizeof(cpu), t->cpu < 0 ? "-" : "%d", t->cpu);
				snprintf(stk, sizeof(stk), "%s/%s", human(t->stk_used),
					 human(t->stk_size ? t->stk_size : UNKNOWN));
				line("%10s %4d %6.1f %17s %9s  %4d %3s %-12s   %s", "", t->tid, t->pct,
				     "", stk, t->prio, cpu, state_name(t->state), t->name[0] ? t->name : "-");
			}
		} else if (!line("%10d %4d %6.1f %8s %8s %9s  %s", p->pid, p->nthreads, p->pct,
				 human(p->rss), human(p->priv), human(p->stack), p->name))
			break;
	}
}

static void json_str(const char *s)
{
	putchar('"');
	for (; *s; s++) {
		unsigned char ch = *s;

		if (ch == '"' || ch == '\\')
			printf("\\%c", ch);
		else if (ch < 0x20 || ch >= 0x7f)
			printf("\\u%04x", ch);
		else
			putchar(ch);
	}
	putchar('"');
}

static void json_num(const char *key, uint64_t v)
{
	if (v == UNKNOWN)
		printf(",\"%s\":null", key);
	else
		printf(",\"%s\":%" PRIu64, key, v);
}

/* One JSON object per sample, on one line. Sizes are in bytes. */
static void print_json(struct snap *s)
{
	size_t i, j;
	int c;

	printf("{\"cpu\":{\"count\":%d,\"total_percent\":%.1f,\"core_percent\":[", ncpu, s->total);
	for (c = 0; c < ncpu; c++)
		printf("%s%.1f", c ? "," : "", s->core[c]);
	printf("]},\"memory\":{\"page_size\":%ld", (long)sysconf(_SC_PAGESIZE));
	json_num("total", s->mem_total);
	json_num("free", s->mem_free);
	json_num("kernel", s->mem_kernel);
	json_num("file_cache", s->mem_cache);
	json_num("shared", s->mem_shared);
	json_num("reserved", s->mem_reserved);
	printf("},\"processes\":[");
	for (i = 0; i < s->np; i++) {
		struct proc *p = &s->p[i];

		printf("%s{\"pid\":%d,\"ppid\":%d,\"name\":", i ? "," : "", p->pid, p->ppid);
		json_str(p->name);
		printf(",\"threads\":%d,\"cpu_percent\":%.1f", p->nthreads, p->pct);
		json_num("rss", p->rss);
		json_num("private", p->priv);
		json_num("stack", p->stack);
		if (opt_threads) {
			printf(",\"thread_list\":[");
			for (j = p->first; j < p->first + p->count; j++) {
				struct thread *t = &s->t[j];

				printf("%s{\"tid\":%d,\"name\":", j > p->first ? "," : "", t->tid);
				json_str(t->name);
				printf(",\"cpu_percent\":%.1f,\"priority\":%d,\"last_cpu\":", t->pct, t->prio);
				if (t->cpu < 0)
					printf("null");
				else
					printf("%d", t->cpu);
				printf(",\"state\":\"%s\"", state_name(t->state));
				json_num("stack_used", t->stk_used);
				json_num("stack_size", t->stk_size ? t->stk_size : UNKNOWN);
				putchar('}');
			}
			putchar(']');
		}
		putchar('}');
	}
	puts("]}");
}

/* ---- live view ---- */

static struct termios saved_tty;
static int tty_changed;

static void restore_tty(void)
{
	if (tty_changed) {
		tcsetattr(STDIN_FILENO, TCSAFLUSH, &saved_tty);
		fputs("\033[?25h\033[?1049l", stdout);
		fflush(stdout);
		tty_changed = 0;
	}
}

static void on_signal(int sig)
{
	if (sig == SIGWINCH)
		resized = 1;
	else
		stop_now = 1;
}

static void start_tty(void)
{
	struct termios t;

	if (tcgetattr(STDIN_FILENO, &saved_tty) == -1)
		die("cannot set up the terminal: %s", strerror(errno));
	t = saved_tty;
	t.c_lflag &= ~(ICANON | ECHO);
	t.c_cc[VMIN] = 0;
	t.c_cc[VTIME] = 0;
	atexit(restore_tty);
	tty_changed = 1;
	tcsetattr(STDIN_FILENO, TCSAFLUSH, &t);
	fputs("\033[?1049h\033[?25l", stdout);
}

static void window_size(void)
{
	struct winsize w;

	out_rows = 24;
	out_cols = 80;
	if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &w) == 0 && w.ws_row > 0 && w.ws_col > 0) {
		out_rows = w.ws_row;
		out_cols = w.ws_col;
	}
}

static void sort_procs(struct snap *s)
{
	qsort(s->p, s->np, sizeof(*s->p), opt_sort == 'm' ? by_mem : opt_sort == 'p' ? by_pid : by_cpu);
}

static void draw(struct snap *s)
{
	sort_procs(s);
	out_used = 0;
	if (opt_json) {
		print_json(s);
	} else if (opt_batch) {
		print_text(s);
	} else {
		window_size();
		out_rows--;	/* the last row has the keys */
		fputs("\033[H", stdout);
		print_text(s);
		printf("\033[J\033[%d;1H\033[7m%.*s\033[0m\033[K", out_rows + 1, out_cols,
		       " q quit  t threads  a all threads  c by CPU  m by memory  p by PID ");
	}
	fflush(stdout);
}

/* Wait for the next sample and act on keys; 1: a key asks for a new sample */
static int wait_keys(struct snap *shown, uint64_t until)
{
	while (!stop_now) {
		uint64_t now = now_ns();
		struct pollfd pfd = { .fd = STDIN_FILENO, .events = POLLIN };
		int ms = now >= until ? 0 : (int)((until - now + 999999) / 1000000);
		char key;

		if (opt_batch || opt_json) {
			if (ms == 0)
				return 0;
			poll(NULL, 0, ms);
			continue;
		}
		if (resized) {
			resized = 0;
			if (shown)
				draw(shown);
		}
		if (poll(&pfd, 1, ms) > 0) {
			if (read(STDIN_FILENO, &key, 1) != 1) {
				stop_now = 1;	/* the terminal is gone */
				break;
			}
			switch (key) {
			case 'q': stop_now = 1; break;
			case 't': opt_threads = !opt_threads; return 1;
			case 'a': opt_all = !opt_all; break;
			case 'c': case 'm': case 'p': opt_sort = key; break;
			default: continue;
			}
			if (shown && !stop_now)
				draw(shown);
		} else if (now_ns() >= until)
			return 0;
	}
	return 0;
}

static void usage(FILE *f)
{
	fprintf(f,
"Usage: qnx-resmon [options]\n"
"Shows CPU use (total, each core, each process, each thread) and memory use\n"
"(total, free, each process, each thread's stack) of a QNX system.\n"
"On a terminal it keeps updating; else it prints one sample and exits.\n"
"\n"
"  -t          show threads (those that used the CPU; with -p PID, all)\n"
"  -a          show idle threads too (implies -t)\n"
"  -p PID      only this process\n"
"  -s c|m|p    sort processes by CPU (default), memory or PID\n"
"  -d SECONDS  time between samples (default 1, at least 0.1)\n"
"  -n COUNT    stop after COUNT samples\n"
"  -b          print plain text instead of the live view\n"
"  -j          print JSON, one object per sample and line, sizes in bytes\n"
"  -h, --help  this text\n"
"  -V          version\n"
"\n"
"CPU%% of a process or thread is of one core: 200%% is two cores' worth. The\n"
"total and the cores go to 100%%. RSS is the memory a process has mapped,\n"
"shared libraries included, so the RSS of all processes adds up to more than\n"
"is in use. PRIVATE is what it shares with no other. A thread shares all\n"
"memory with its process but its stack, shown as in use/reserved. Other\n"
"users' stacks (-) can be read by root only.\n");
}

int main(int argc, char **argv)
{
	struct snap s[2];
	double delay = 1;
	long count = 0, done = 0;
	int c, cur = 0, i;
	char *end;
	struct sigaction sa;

	progname = "qnx-resmon";
	if (argc > 1 && strcmp(argv[1], "--help") == 0) {
		usage(stdout);
		return 0;
	}
	while ((c = getopt(argc, argv, "tap:s:d:n:bjhV")) != -1)
		switch (c) {
		case 't': opt_threads = 1; break;
		case 'a': opt_threads = opt_all = 1; break;
		case 'p':
			opt_pid = strtol(optarg, &end, 10);
			if (*end || end == optarg || opt_pid < 1)
				die("-p: '%s' is not a process ID", optarg);
			break;
		case 's':
			if (!optarg[0] || !strchr("cmp", optarg[0]) || optarg[1])
				die("-s: c, m or p, not '%s'", optarg);
			opt_sort = optarg[0];
			break;
		case 'd':
			delay = strtod(optarg, &end);
			if (*end || end == optarg || !(delay >= 0.1 && delay <= 86400))
				die("-d: 0.1 to 86400 seconds, not '%s'", optarg);
			break;
		case 'n':
			count = strtol(optarg, &end, 10);
			if (*end || end == optarg || count < 1)
				die("-n: '%s' is not a count", optarg);
			break;
		case 'b': opt_batch = 1; break;
		case 'j': opt_json = 1; break;
		case 'h': usage(stdout); return 0;
		case 'V': puts("qnx-resmon " VERSION); return 0;
		default: usage(stderr); return 2;
		}
	if (optind < argc) {
		usage(stderr);
		return 2;
	}
	if (!opt_json && !opt_batch && !(isatty(STDIN_FILENO) && isatty(STDOUT_FILENO))) {
		opt_batch = 1;
		if (!count)
			count = 1;
	}

	ncpu = _syspage_ptr->num_cpu;
	memset(s, 0, sizeof(s));
	for (i = 0; i < 2; i++) {
		s[i].idle = calloc(ncpu, sizeof(uint64_t));
		s[i].idle_when = calloc(ncpu, sizeof(uint64_t));
		s[i].core = calloc(ncpu, sizeof(double));
		if (!s[i].idle || !s[i].idle_when || !s[i].core)
			die("out of memory");
	}
	memset(&sa, 0, sizeof(sa));
	sa.sa_handler = on_signal;
	sigaction(SIGINT, &sa, NULL);
	sigaction(SIGTERM, &sa, NULL);
	sigaction(SIGHUP, &sa, NULL);
	sigaction(SIGWINCH, &sa, NULL);

	sample(&s[0]);
	if (opt_pid != -1 && s[0].np == 0)
		die("no process %d", opt_pid);
	if (!opt_json && !opt_batch)
		start_tty();
	while (!stop_now) {
		int again = wait_keys(done ? &s[cur] : NULL, s[cur].when + (uint64_t)(delay * 1e9));

		if (stop_now)
			break;
		if (again)
			/* threads were not in the last sample: measure anew */
			sample(&s[cur]), poll(NULL, 0, 200);
		sample(&s[!cur]);
		if (opt_pid != -1 && s[!cur].np == 0) {
			restore_tty();
			fprintf(stderr, "%s: process %d has ended\n", progname, opt_pid);
			return done ? 0 : 1;
		}
		compare(&s[cur], &s[!cur]);
		cur = !cur;
		if (done && opt_batch && !opt_json)
			putchar('\n');
		draw(&s[cur]);
		done++;
		if (count && done >= count)
			break;
	}
	return 0;
}
