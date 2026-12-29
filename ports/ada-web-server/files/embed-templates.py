#!/usr/bin/env python3
"""embed-templates.py <root package> <output dir> <file>...

What AWS's own tool awsres does ("awsres -r <root> -o <dir> <files>"): one Ada package per
file with its bytes, and a root package that registers them with AWS.Resources.Embedded.
awsres itself is an AWS program: a cross build would first need GNATcoll and AWS for the
build machine. The time of the resources is fixed, so that builds are reproducible."""
import hashlib, os, sys

root, out, files = sys.argv[1], sys.argv[2], sorted(sys.argv[3:])
withs, regs = [], []
for f in files:
    name = os.path.basename(f)
    unit = "p_" + hashlib.sha1(name.encode()).hexdigest()
    data = open(f, "rb").read()
    rows = [", ".join(str(b) for b in data[i:i + 14]) for i in range(0, len(data), 14)]
    body = ",\n       ".join(rows) if rows else "1 .. 0 => <>"
    with open(os.path.join(out, f"{root}-{unit}.ads"), "w") as o:
        o.write(f"""pragma Style_Checks (Off);

with Ada.Streams;

package {root}.{unit} is

   use Ada.Streams;

   Content : aliased constant Stream_Element_Array :=
      [{body}];

end {root}.{unit};
""")
    withs.append(f"with {root}.{unit};")
    regs.append(f"""         Register
            ("{name}",
             {root}.{unit}.Content'Access,
             GNAT.Calendar.Time_Of (2025, 1, 1, 0, 0, 0, 0.0));""")
with open(os.path.join(out, f"{root}.ads"), "w") as o:
    o.write(f"package {root} is\n\n   procedure Init;\n   --  Register all resources files\n\nend {root};\n")
nl = "\n"
with open(os.path.join(out, f"{root}.adb"), "w") as o:
    o.write(f"""pragma Style_Checks (Off);

{nl.join(withs)}
with AWS.Resources.Embedded;
with GNAT.Calendar;

package body {root} is

   Initialized : Boolean := False;

   procedure Init is
      use AWS.Resources.Embedded;
   begin
      if not Initialized then
         Initialized := True;
{nl.join(regs)}
      end if;
   end Init;

begin
   Init;
end {root};
""")
