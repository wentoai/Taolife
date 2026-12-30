# syntax=docker/dockerfile:1

# ---------- 构建阶段 ----------
FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /workspace

# 先复制 POM 以利用依赖缓存
COPY pom.xml ./
COPY taolife-common/pom.xml taolife-common/
COPY taolife-app/pom.xml taolife-app/
COPY taolife-biz/pom.xml taolife-biz/
COPY taolife-biz/taolife-identity/pom.xml taolife-biz/taolife-identity/
COPY taolife-biz/taolife-wisdom/pom.xml taolife-biz/taolife-wisdom/
COPY taolife-biz/taolife-aicore/pom.xml taolife-biz/taolife-aicore/
COPY taolife-biz/taolife-aichat/pom.xml taolife-biz/taolife-aichat/
COPY taolife-biz/taolife-plan/pom.xml taolife-biz/taolife-plan/
COPY taolife-biz/taolife-fee/pom.xml taolife-biz/taolife-fee/
RUN mvn -B -q -DskipTests dependency:go-offline

COPY . .
RUN mvn -B -DskipTests package

# ---------- 运行阶段 ----------
FROM eclipse-temurin:25-jre
WORKDIR /app

RUN groupadd --system taolife && useradd --system --gid taolife taolife
COPY --from=build /workspace/taolife-app/target/taolife-app-1.0.0.jar /app/app.jar
USER taolife

ENV JAVA_OPTS="-XX:MaxRAMPercentage=75.0 -Duser.timezone=Asia/Shanghai"
EXPOSE 35515

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
