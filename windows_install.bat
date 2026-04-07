winget install astral-sh.uv -h --accept-source-agreements
uv python install 3.12.7
uv python pin 3.12.7
uv init --bare
uv add numpy matplotlib pip opencv-python open3d open3d-ml
uv sync