FROM python:latest
ADD app /app
WORKDIR /app
# Копируем ВСЕ файлы из директории backend-report внутрь контейнера
COPY . /app
RUN pip install -r requirements.txt
ENTRYPOINT ["python"]
CMD ["app.py"]
EXPOSE 8080