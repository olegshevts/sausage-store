FROM python:latest
WORKDIR /app
# Копируем ВСЕ файлы из директории backend-report внутрь контейнера
COPY . /app
RUN pip install -r requirements.txt \
    # Создаём директорию reports
    && mkdir -p /app/reports
ENTRYPOINT ["python"]
CMD ["app.py"]
EXPOSE 8080
