FROM nginx
RUN rm -rf /usr/share/nginx/html/index.html
#RUN echo "<h1>Hi, I am running 1.0.0 version</h1>" > /usr/share/nginx/html/index.html
#RUN echo "<h1>Hi, I am running 1.1.0 version</h1>" > /usr/share/nginx/html/index.html
RUN echo "<h1>Hi, I am running 1.2.0 version</h1>" > /usr/share/nginx/html/index.html