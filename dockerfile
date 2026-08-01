
FROM python:3.12-slim

WORKDIR /app

COPY . .

RUN pip install Django==6.0.7
RUN pip install PyMySQL
RUN pip install python-dotenv

EXPOSE 8000

CMD ["sh","-c","python manage.py migrate && python manage.py loaddata data.json && python manage.py runserver 0.0.0.0:8000"]