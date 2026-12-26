ARG NGINX_IMAGE=nginx@sha256:0985e772fb9f729e6fa0980da05fca5d9c468e870eed43071545afa9d2e27d94
FROM ${NGINX_IMAGE}
COPY nginx.conf /etc/nginx/nginx.conf
COPY --chmod=755 api /app/api
COPY next /app/next
COPY quizzes /app/quizzes
COPY metadata /app/metadata
COPY web /usr/share/nginx/html
# A release-wide validator: its digest changes whenever any published file changes.
RUN cd /usr/share/nginx/html && digest=$(find . -type f -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -c1-32) \
  && printf 'set $quiz_etag '"'"'W/"%s"'"'"';\n' "$digest" > /etc/nginx/quiz-release.conf && nginx -t
WORKDIR /app
USER 10001:10001
EXPOSE 8080
CMD ["nginx", "-g", "daemon off;"]
