# Updated Python environments

Original revision `f3a469b6cbe5023fd1d6bc6366a6ccfeeadac2d0`. Use these separate profiles for new work. The original pins, historical checksums and research outputs remain unchanged. For exact historical replication use the original revision in an isolated offline environment with trusted archived inputs. Do not mix the two environments or reuse old wheel hashes for new packages.

The updated profiles use Pillow 13.0.0 and, where present, pypdf 7.4.2. Relative includes are expanded. These profiles do not establish numerical or visual equivalence. Compare outputs before replacing published material.

Choose the profile matching the original path below. Use Python 3.12 in a new virtual environment per profile. For an add-on profile, use its matching base environment.

~~~sh
python3.12 -m venv .venv-review
. .venv-review/bin/activate
python -m pip install -r security-environments/requirements-01.txt
python -m pip check
~~~

## Verification and limits

Each distinct profile passed installation, pip check and synthetic PNG, JPEG and TIFF round trips under Python 3.12 on macOS. Profiles with pypdf passed a synthetic PDF round trip. Matplotlib profiles rendered a small synthetic chart. No participant data, model fitting or manuscript regeneration was involved.

Pillow 13.0.0 still has a [moderate ImageMath advisory](https://github.com/advisories/GHSA-rr9w-vmjp-9cg9) with no patched version listed at review time. Use trusted inputs only. Avoid ImageMath division and modulo with external inputs. Review any future fix before use.

## Source files and original SHA-256 digests

### requirements-01.txt

- `03_analysis/environment/requirements-lock-python312.txt`  `0d85933fe6943165427c5c9e07df06e1f20b62ab1e017ae963eb28523c5f4a4e`
