FROM python:3.13-slim

# uv 바이너리 복사
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

# uv 동작 최적화 및 가상환경 PATH 등록
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    PYTHONUNBUFFERED=1 \
    PATH="/app/.venv/bin:$PATH"

WORKDIR /app

# 의존성 파일만 먼저 복사해 레이어 캐시 활용
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-install-project --no-dev

# 전체 소스 코드 복사 및 프로젝트 설치
COPY . .
RUN uv sync --frozen --no-dev

EXPOSE 8000

# 실제 FastAPI 앱 진입점(모듈명:객체명)과 포트에 맞게 수정하세요
CMD ["uvicorn", "main:app", "--app-dir", "src", "--host", "0.0.0.0", "--port", "8000"]