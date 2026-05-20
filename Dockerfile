FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY . .
RUN mvn -q -B -Dmaven.test.skip=true clean package
RUN set -eux; \
    JAR_PATH=$(find /app -type f -name '*.jar' ! -name '*-sources.jar' ! -name '*-javadoc.jar' ! -path '*/archive-tmp/*' ! -path '*/surefire/*' ! -path '*/failsafe/*' | head -n 1); \
    test -n "$JAR_PATH" || { echo 'No jar artifact found after Maven build'; exit 1; }; \
    cp "$JAR_PATH" /app/app.jar

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/app.jar /app/app.jar
ENV APP_MAIN_CLASS=""
EXPOSE 8080
ENTRYPOINT ["sh", "-c", "if unzip -p /app/app.jar META-INF/MANIFEST.MF 2>/dev/null | tr -d '\r' | grep -Eq '^(Main-Class|Start-Class):'; then exec java -jar /app/app.jar; elif [ -n \"$APP_MAIN_CLASS\" ]; then exec java -cp /app/app.jar \"$APP_MAIN_CLASS\"; else echo 'Jar has no Main-Class and no detected main class. Set APP_MAIN_CLASS env var.'; exit 1; fi"]
