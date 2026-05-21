# PostgreSQL Test (Tomcat + Spring MVC + MyBatis)

## Tomcat 실행

cd /workspaces/postgresql_test
mvn clean package

pkill -f '/workspaces/postgresql_test/apache-tomcat-9.0.105' || true
sleep 2

rm -f apache-tomcat-9.0.105/webapps/postgresql-test.war
rm -rf apache-tomcat-9.0.105/webapps/postgresql-test
cp target/postgresql-test.war apache-tomcat-9.0.105/webapps/postgresql-test.war

apache-tomcat-9.0.105/bin/catalina.sh run

## URL (Forward)
http://127.0.0.1:8081/postgresql-test/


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

## 추가 참고 사항

### 실행/배포 팁
- 이 프로젝트의 Tomcat 포트는 기본 `8080`이 아니라 `apache-tomcat-9.0.105/conf/server.xml` 기준 `8081`입니다.
- 동일한 Tomcat 인스턴스가 이미 떠 있는 상태에서 다시 `catalina.sh run`이나 `startup.sh`를 실행하면 `Address already in use`로 실패합니다.
- `shutdown.sh`가 정상 종료되지 않는 경우가 있어, 재배포 전에는 아래처럼 프로세스를 먼저 정리하는 편이 안정적입니다.

```bash
pkill -f '/workspaces/postgresql_test/apache-tomcat-9.0.105' || true
sleep 2
```

- `startup.sh`는 성공 메시지만 출력하고 바로 끝나므로, 실제 기동 확인은 로그나 포트로 확인해야 합니다.
- 포그라운드 로그를 직접 보려면 `apache-tomcat-9.0.105/bin/catalina.sh run`을 사용하는 편이 디버깅에 유리합니다.

### 배포 방식
- 현재 앱은 `postgresql-test.war`로 배포하면 컨텍스트 경로가 `/postgresql-test`입니다.
- `ROOT.war`로 배포하면 루트(`/`)로 열 수 있습니다.
- 이전 배포 산출물이 남아 있으면 JSP/정적 리소스가 꼬일 수 있으니, 재배포 시 `webapps/postgresql-test`, `webapps/ROOT`, `work/` 정리를 같이 하는 편이 안전합니다.

### 주요 진입점
- 메인 화면: `src/main/webapp/index.jsp`
- 테스트 API 컨트롤러: `src/main/java/xbolt/test/mdl/mdlInfo/ModelInfoMgtActionApiPgTestController.java`
- 공통 컨트롤러 베이스: `src/main/java/xbolt/cmm/controller/XboltController.java`
- 참고용 원본/레퍼런스 소스: `ref/`

### API 참고
- 현재 구현된 주요 테스트 API는 `/test/getModelElmList_pg.do` 입니다.
- 주요 파라미터는 `s_itemID`, `modelID`, `gridChk`, `classCode`, `searchKey`, `searchValue`, `groupClassCode`, `groupElementCode`, `languageID` 입니다.
- `gridChk` 값에 따라 분기됩니다.
- `element`: 모델 요소 목록
- `group`: 그룹 요소 목록
- `connection`: 연결 정보 목록

### 정적 리소스
- DHTMLX 리소스는 `src/main/webapp/assets/dhtmlx/`에 있습니다.
- 동일 파일이 `src/main/webapp/WEB-INF/`에도 있으므로, 리소스 교체 시 실제 JSP에서 어느 경로를 참조하는지 같이 확인하는 것이 좋습니다.

### 로그 위치
- 주요 로그: `apache-tomcat-9.0.105/logs/catalina.out`
- 일자별 로그: `apache-tomcat-9.0.105/logs/catalina.YYYY-MM-DD.log`
- 앱 기동 문제는 `SEVERE`, `Exception`, `Caused by` 키워드로 먼저 확인하면 빠릅니다.
