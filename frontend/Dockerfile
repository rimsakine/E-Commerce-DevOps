FROM nginx:alpine
COPY nginx.conf /etc/nginx/nginx.conf
COPY dist/novastore-auth/browser/ /usr/share/nginx/html/
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["nginx", "-g", "daemon off;"]
