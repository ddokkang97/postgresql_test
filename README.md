# PostgreSQL Test (Tomcat + Spring MVC + MyBatis)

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
curl "http://localhost:8080/postgresql-test/test/getModelElmList_pg.do?modelID=1&gridChk=element&languageID=1042"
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
