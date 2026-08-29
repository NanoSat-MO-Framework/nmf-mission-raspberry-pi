# Build and run the NMF Raspberry Pi mission.
#
# author: N Wiegand
#

FROM maven:3.9-eclipse-temurin-21 AS nmfMainBuilder

WORKDIR /nmf/

# Clone the NMF and switch to the release this mission builds against. The NMF is
# built from source rather than resolved from Maven Central, because the simulator
# and the Orekit resources it needs were not published there for 5.0.
RUN git clone https://github.com/esa/nanosat-mo-framework.git
RUN cd /nmf/nanosat-mo-framework && git checkout v5.0

RUN cd /nmf/nanosat-mo-framework && mvn install

# build some apps
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/edge-ai && mvn clean install -Pgenerate-nmf-package
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/benchmark && mvn clean install -Pgenerate-nmf-package
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/gps && mvn clean install -Pgenerate-nmf-package
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/camera && mvn clean install -Pgenerate-nmf-package
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/hello-world-full && mvn clean install -Pgenerate-nmf-package
RUN cd /nmf/nanosat-mo-framework/sdk/examples-apps/publish-clock && mvn clean install -Pgenerate-nmf-package


FROM maven:3.9-eclipse-temurin-21 AS nmfRpiMissionBuilder

WORKDIR /nmf/

COPY . .

# copy NMF main libs from previous build
RUN mkdir /root/.m2
COPY --from=nmfMainBuilder /root/.m2/ /root/.m2

# Build the mission. The SSH deployment lives in the deploy-on-rpi profile, which
# is not activated here.
RUN mvn install



FROM eclipse-temurin:21-jre-alpine AS nmfRpiMissionRunner

WORKDIR /nanosat-mo-framework/

RUN apk update && apk add --no-cache sudo bash

# copy files from previous build and install the NMF Supervisor
COPY --from=nmfRpiMissionBuilder /nmf/space-file-system/target/space-filesystem/nanosat-mo-framework/ /nanosat-mo-framework/

# This image runs on Alpine, whose user and group commands come from BusyBox. The
# generated script detects that from NMF 5.1 onwards; against 5.0 it takes the
# commands of a full distribution and fails here.
RUN chmod +x setup_linux_userspace.sh && ./setup_linux_userspace.sh

# copy apps
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/edge-ai/target/*.nmfpack /nanosat-mo-framework/packages
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/benchmark/target/*.nmfpack /nanosat-mo-framework/packages
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/gps/target/*.nmfpack /nanosat-mo-framework/packages
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/camera/target/*.nmfpack /nanosat-mo-framework/packages
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/hello-world-full/target/*.nmfpack /nanosat-mo-framework/packages
COPY --from=nmfMainBuilder /nmf/nanosat-mo-framework/sdk/examples-apps/publish-clock/target/*.nmfpack /nanosat-mo-framework/packages

# copy kepler elements configuration template for orbit simulation
COPY ./space-file-system/src/main/resources/orbital-dynamics-configuration/* ./

# configure orbital dynamics and start NMF Supervisor
CMD /nanosat-mo-framework/configure_orbital_dynamics.sh && su nmf-admin -c /nanosat-mo-framework/start_supervisor.sh
