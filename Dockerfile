# Base image: Apache Tomcat 9 + JDK 21 (hỗ trợ javax.servlet của project)
FROM tomcat:9.0-jdk21-temurin

# Xóa các app mặc định của Tomcat (docs, examples, manager...)
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy tài nguyên web vào thư mục ROOT để chạy thẳng tại domain gốc (/)
COPY WEB-INF /usr/local/tomcat/webapps/ROOT/WEB-INF
COPY webContent /usr/local/tomcat/webapps/ROOT/webContent
COPY public /usr/local/tomcat/webapps/ROOT/public
COPY index.jsp /usr/local/tomcat/webapps/ROOT/index.jsp

# Copy mã nguồn Java để biên dịch sạch bên trong container
COPY src /tmp/src

RUN mkdir -p /usr/local/tomcat/webapps/ROOT/WEB-INF/classes && \
    find /tmp/src -name "*.java" > /tmp/sources.txt && \
    javac -encoding UTF-8 \
        -cp "/usr/local/tomcat/webapps/ROOT/WEB-INF/lib/*:/usr/local/tomcat/lib/*" \
        -d /usr/local/tomcat/webapps/ROOT/WEB-INF/classes \
        @/tmp/sources.txt && \
    rm -rf /tmp/src /tmp/sources.txt

# Mở cổng mặc định
EXPOSE 8080

# Tự động nhận biến PORT của Railway/Render (mặc định 8080 nếu không có) rồi khởi động Tomcat
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/g\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]
