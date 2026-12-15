######################
# Build dependencies #
######################
FROM maven:3.9.11-eclipse-temurin-21

RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY ./pom.xml ./pom.xml
COPY ./src ./src

# Resolve dependencies and compile the tests at build time so container start
# does not download or compile the project's test sources. test-compile runs no
# tests, so the build makes no calls to live endpoints.
# The second command runs a suite filtered to no tests, which makes Maven download
# surefire and its JUnit provider without calling live endpoints, so `mvn test` at
# container start needs no Maven Central access. The expected "no tests discovered"
# error is ignored; resolution and compile failures still fail the build.
RUN mvn -B test-compile \
 && mvn -B test -Dtest=E2ECoreTestSuite -Dgroups=no-such-tag -Dmaven.test.failure.ignore=true

######################
# Configure env vars #
######################
ENV E2E_SUITES ""
ENV E2E_ARGS_JSON ""

ENV E2E_ENV ""
ENV E2E_IDENTITY_SCOPE ""
ENV E2E_PHONE_SUPPORT ""

ENV UID2_CORE_E2E_OPERATOR_API_KEY ""
ENV UID2_CORE_E2E_OPTOUT_API_KEY ""
ENV UID2_CORE_E2E_OPTOUT_INTERNAL_API_KEY ""
ENV UID2_CORE_E2E_CORE_URL ""
ENV UID2_CORE_E2E_OPTOUT_URL ""
ENV UID2_CORE_E2E_LOCALSTACK_URL ""

ENV UID2_OPERATOR_E2E_CLIENT_SITE_ID ""
ENV UID2_OPERATOR_E2E_CLIENT_API_KEY ""
ENV UID2_OPERATOR_E2E_CLIENT_API_SECRET ""
ENV UID2_OPERATOR_E2E_CLIENT_API_KEY_SHARING_RECIPIENT ""
ENV UID2_OPERATOR_E2E_CLIENT_API_SECRET_SHARING_RECIPIENT ""
ENV UID2_OPERATOR_E2E_CLIENT_API_KEY_NON_SHARING_RECIPIENT ""
ENV UID2_OPERATOR_E2E_CLIENT_API_SECRET_NON_SHARING_RECIPIENT ""
ENV UID2_OPERATOR_E2E_CSTG_SUBSCRIPTION_ID ""
ENV UID2_OPERATOR_E2E_CSTG_SERVER_PUBLIC_KEY ""
ENV UID2_OPERATOR_E2E_CSTG_ORIGIN ""
ENV UID2_OPERATOR_E2E_CSTG_INVALID_ORIGIN ""

ENV UID2_PIPELINE_E2E_CORE_URL ""
ENV UID2_PIPELINE_E2E_OPERATOR_URL ""
ENV UID2_PIPELINE_E2E_OPERATOR_TYPE ""
ENV UID2_PIPELINE_E2E_OPERATOR_CLOUD_PROVIDER ""

CMD mvn test -Dtest="${E2E_SUITES}"
