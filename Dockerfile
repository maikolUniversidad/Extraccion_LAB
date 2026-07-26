# Imagen liviana — extracción usa API REST (sin Chrome en contenedor)
FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Instalar en lotes para evitar picos de memoria (segfault en Hyper-V con 4GB)
COPY requirements-docker.txt .

# Lote 1: framework web y HTTP
RUN pip install --no-cache-dir \
    --trusted-host pypi.org \
    --trusted-host pypi.python.org \
    --trusted-host files.pythonhosted.org \
    fastapi==0.115.5 uvicorn[standard]==0.32.1 pydantic==2.9.2 \
    requests==2.32.3 httpx==0.28.1 python-dotenv==1.0.1

# Lote 2: parsing HTML/docs
RUN pip install --no-cache-dir \
    --trusted-host pypi.org \
    --trusted-host pypi.python.org \
    --trusted-host files.pythonhosted.org \
    beautifulsoup4==4.12.3 lxml==5.3.0 \
    pdfplumber==0.11.4 python-docx==1.1.2 openpyxl==3.1.5

# Lote 3: scheduler y DB
RUN pip install --no-cache-dir \
    --trusted-host pypi.org \
    --trusted-host pypi.python.org \
    --trusted-host files.pythonhosted.org \
    APScheduler==3.10.4 SQLAlchemy==2.0.36

COPY . .

RUN mkdir -p data/raw data/processed data/vectors logs

ENV PORT=8000
ENV DB_PATH=/app/data/extraccion_lab.db
ENV PYTHONUNBUFFERED=1
ENV SELENIUM_DISPONIBLE=0

EXPOSE 8000

CMD ["python", "-m", "extraccion_lab.main"]
