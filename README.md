# PostgreSQL Test (Tomcat + Spring MVC + MyBatis)

## Tomcat 실행

cd /workspaces/postgresql_test
mvn clean package

/workspaces/postgresql_test/apache-tomcat-9.0.105/bin/shutdown.sh
sleep 3
rm -f /workspaces/postgresql_test/apache-tomcat-9.0.105/webapps/ROOT.war
rm -rf /workspaces/postgresql_test/apache-tomcat-9.0.105/webapps/ROOT
rm -rf /workspaces/postgresql_test/apache-tomcat-9.0.105/work/
cp target/postgresql-test.war /workspaces/postgresql_test/apache-tomcat-9.0.105/webapps/ROOT.war
/workspaces/postgresql_test/apache-tomcat-9.0.105/bin/startup.sh

## URL
https://cuddly-happiness-969prgrw5ww6crj5-8080.app.github.dev/


## 1) PostgreSQL 시작 (Docker)
```bash
cd /workspaces/postgresql_test
docker compose up -d
docker compose ps
```

## 2) Build WAR
```bash
cd /workspaces/postgresql_test
mvn clean package
```

## 3) Tomcat 9 준비
```bash
cd /workspaces/postgresql_test
curl -LO https://archive.apache.org/dist/tomcat/tomcat-9/v9.0.105/bin/apache-tomcat-9.0.105.tar.gz
tar -xzf apache-tomcat-9.0.105.tar.gz
```

## 4) PostgreSQL JDBC 드라이버 배치 (Tomcat lib)
```bash
cp ~/.m2/repository/org/postgresql/postgresql/42.7.3/postgresql-42.7.3.jar apache-tomcat-9.0.105/lib/
```

## 5) WAR 배포
```bash
cp target/postgresql-test.war apache-tomcat-9.0.105/webapps/
```

## 6) Tomcat 실행
```bash
apache-tomcat-9.0.105/bin/startup.sh
```

## 7) API 호출
```bash
curl "https://cuddly-happiness-969prgrw5ww6crj5-8080.app.github.dev/"
```

## 8) 종료
```bash
apache-tomcat-9.0.105/bin/shutdown.sh
docker compose down
```

## 참고
- JNDI DataSource는 `src/main/webapp/META-INF/context.xml`에 포함되어 WAR 배포 시 적용됩니다.
- DB 컨테이너는 `docker-compose.yml`과 `docker/postgres/init/01-xbolt-minimal.sql`로 초기화됩니다.
- DB 접속 정보는 요청하신 값(`localhost:5432/OLM_MASTER_TEST`, `postgres` / `Sfolm2026`)으로 설정되어 있습니다.
