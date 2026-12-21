# Sentence Transformers: text (and image) embeddings with transformer models
# -- SentenceTransformer.encode() into vectors, similarity (cosine, dot,
# euclidean), semantic search, paraphrase mining, clustering, CrossEncoder
# rerankers, SparseEncoder, and fine-tuning (SentenceTransformerTrainer,
# losses, evaluators). Models are made of modules (Transformer, Pooling,
# Dense, Normalize, ...) on python3-transformers and python3-torch (CPU only
# on this system).
# Text models need nothing more. The optional extras are not required:
# "image" (transformers[vision]: torchvision, Pillow) for image models such
# as CLIP, "audio"/"video" likewise, and "train" (datasets, accelerate) for
# SentenceTransformerTrainer.
# Pure Python: the published wheel is platform independent, so it is
# installed as released (see scripts/lib/pywheel.sh).
VERSION=6.3.0
TARBALL=https://files.pythonhosted.org/packages/81/33/efddeeec49af6ddae162e2824c77f8b1136c2ad43ec8d8fec53fb70c93ef/sentence_transformers-6.3.0-py3-none-any.whl
SHA256=fb89d876edb6cb3a82b7a90f74bd7eb1118412ffabe56b249bd1884d35e705db
# Requires-Dist: transformers, tokenizers, huggingface-hub, torch, numpy,
# scikit-learn, scipy, typing_extensions, tqdm.
DEPS="python3 python3-transformers python3-tokenizers python3-huggingface-hub python3-torch numpy python3-scikit-learn python3-scipy python3-typing-extensions python3-tqdm"
# Python modules are imported, not linked: what they need is named here.
RUNTIME_DEPS="python3 python3-transformers python3-tokenizers python3-huggingface-hub python3-torch numpy python3-scikit-learn python3-scipy python3-typing-extensions python3-tqdm"
BUILDSYS=custom
source "$WS/scripts/lib/pywheel.sh"
do_fetch() { qnx_py_fetch_wheel; }
do_build() { :; }
do_install() { qnx_py_install_pure; }
