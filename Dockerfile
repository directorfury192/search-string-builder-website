FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
COPY requirements.lock .
RUN pip install --no-cache-dir -r requirements.lock && useradd --create-home app
COPY --chown=app:app . .
RUN chmod +x /app/deploy/entrypoint.sh && chown app:app /app
USER app
EXPOSE 8000
ENTRYPOINT ["/app/deploy/entrypoint.sh"]
