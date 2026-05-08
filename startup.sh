#!/bin/bash -aeu
#	This Source Code Form is subject to the terms of the Mozilla Public License, 
#	v. 2.0. If a copy of the MPL was not distributed with this file, You can 
#	obtain one at http://mozilla.org/MPL/2.0/. OpenMRS is also distributed under 
#	the terms of the Healthcare Disclaimer located at http://openmrs.org/license.
#	
#	Copyright (C) OpenMRS Inc. OpenMRS is a registered trademark and the OpenMRS 
#	graphic logo is a trademark of OpenMRS Inc.

# ----------------------------------------------------------------------------------
# OpenMRS Unified Startup Script
# ----------------------------------------------------------------------------------

# 1. Environment Initialization
# ----------------------------------
init_env() {
    # Configurable environment variables
    export OMRS_ADMIN_USER_PASSWORD=${OMRS_ADMIN_USER_PASSWORD:-Admin123}
    export OMRS_ADMIN_PASSWORD_LOCKED=${OMRS_ADMIN_PASSWORD_LOCKED:-false}
    export OMRS_AUTO_UPDATE_DATABASE=${OMRS_AUTO_UPDATE_DATABASE:-true}
    export OMRS_CREATE_DATABASE_USER=${OMRS_CREATE_DATABASE_USER:-false}
    export OMRS_CREATE_TABLES=${OMRS_CREATE_TABLES:-true}
    export OMRS_DEV_DEBUG_PORT=${OMRS_DEV_DEBUG_PORT:-}
    export OMRS_DB=${OMRS_DB:-'mysql'}
    export OMRS_DB_ARGS=${OMRS_DB_ARGS:-}
    export OMRS_DB_EXTRA_ARGS=${OMRS_DB_EXTRA_ARGS:-}
    export OMRS_DB_HOSTNAME=${OMRS_DB_HOSTNAME:-'localhost'}
    export OMRS_DB_JDBC_PROTOCOL=${OMRS_DB_JDBC_PROTOCOL:-}
    export OMRS_DB_NAME=${OMRS_DB_NAME:-'openmrs'}
    export OMRS_DB_PASSWORD=${OMRS_DB_PASSWORD:-'openmrs'}
    export OMRS_DB_PORT=${OMRS_DB_PORT:-3306}
    export OMRS_DB_URL=${OMRS_DB_URL:-}
    export OMRS_DB_USERNAME=${OMRS_DB_USERNAME:-'openmrs'}
    export OMRS_HAS_CURRENT_OPENMRS_DATABASE=${OMRS_HAS_CURRENT_OPENMRS_DATABASE:-true}
    export OMRS_HOME=${OMRS_HOME:-'/openmrs'}
    export OMRS_INSTALL_METHOD=${OMRS_INSTALL_METHOD:-'auto'}
    export OMRS_JAVA_SERVER_OPTS=${OMRS_JAVA_SERVER_OPTS:-'-Dfile.encoding=UTF-8 -server -Djava.security.egd=file:/dev/./urandom -Djava.awt.headless=true -Djava.awt.headlesslib=true'}
    export OMRS_JAVA_MEMORY_OPTS=${OMRS_JAVA_MEMORY_OPTS:-'-XX:NewSize=128m'}
    export OMRS_MODULE_WEB_ADMIN=${OMRS_MODULE_WEB_ADMIN:-true}
    export OMRS_WEBAPP_NAME=${OMRS_WEBAPP_NAME:-'openmrs'}
    export OMRS_SEARCH=${OMRS_SEARCH:-'lucene'}
    export OMRS_SEARCH_CONFIG=${OMRS_SEARCH_CONFIG:-"${OMRS_SEARCH}Config"}
    export OMRS_SEARCH_ES_URIS=${OMRS_SEARCH_ES_URIS:-'http://es:9200'}

    # Dev Build Variables
    export OMRS_BUILD=${OMRS_BUILD:-"false"}
    export OMRS_BUILD_CMD=${OMRS_BUILD_CMD:-"mvn"}
    export OMRS_BUILD_GOALS=${OMRS_BUILD_GOALS:-"install"}
    export OMRS_BUILD_ARGS=${OMRS_BUILD_ARGS:-"-DskipTests -Pskip-all-checks"}

    # Support deprecated environment names
    [ -n "${OMRS_CONFIG_ADMIN_USER_PASSWORD:-}" ] && OMRS_ADMIN_USER_PASSWORD=${OMRS_CONFIG_ADMIN_USER_PASSWORD}
    [ -n "${OMRS_CONFIG_AUTO_UPDATE_DATABASE:-}" ] && OMRS_AUTO_UPDATE_DATABASE=${OMRS_CONFIG_AUTO_UPDATE_DATABASE}
    [ -n "${OMRS_CONFIG_CREATE_DATABASE_USER:-}" ] && OMRS_CREATE_DATABASE_USER=${OMRS_CONFIG_CREATE_DATABASE_USER}
    [ -n "${OMRS_CONFIG_CREATE_TABLES:-}" ] && OMRS_CREATE_TABLES=${OMRS_CONFIG_CREATE_TABLES}
    [ -n "${OMRS_CONFIG_DATABASE:-}" ] && OMRS_DB=${OMRS_CONFIG_DATABASE}
    [ -n "${OMRS_CONFIG_CONNECTION_ARGS:-}" ] && OMRS_DB_ARGS=${OMRS_CONFIG_CONNECTION_ARGS}
    [ -n "${OMRS_CONFIG_CONNECTION_EXTRA_ARGS:-}" ] && OMRS_DB_EXTRA_ARGS=${OMRS_CONFIG_CONNECTION_EXTRA_ARGS}
    [ -n "${OMRS_CONFIG_CONNECTION_SERVER:-}" ] && OMRS_DB_HOSTNAME=${OMRS_CONFIG_CONNECTION_SERVER}
    [ -n "${OMRS_CONFIG_JDBC_URL_PROTOCOL:-}" ] && OMRS_DB_JDBC_PROTOCOL=${OMRS_CONFIG_JDBC_URL_PROTOCOL}
    [ -n "${OMRS_CONFIG_CONNECTION_DATABASE:-}" ] && OMRS_DB_NAME=${OMRS_CONFIG_CONNECTION_DATABASE}
    [ -n "${OMRS_CONFIG_CONNECTION_PASSWORD:-}" ] && OMRS_DB_PASSWORD=${OMRS_CONFIG_CONNECTION_PASSWORD}
    [ -n "${OMRS_CONFIG_CONNECTION_PORT:-}" ] && OMRS_DB_PORT=${OMRS_CONFIG_CONNECTION_PORT}
    [ -n "${OMRS_CONFIG_CONNECTION_URL:-}" ] && OMRS_DB_URL=${OMRS_CONFIG_CONNECTION_URL}
    [ -n "${OMRS_CONFIG_CONNECTION_USERNAME:-}" ] && OMRS_DB_USERNAME=${OMRS_CONFIG_CONNECTION_USERNAME}
    [ -n "${OMRS_CONFIG_HAS_CURRENT_OPENMRS_DATABASE:-}" ] && OMRS_HAS_CURRENT_OPENMRS_DATABASE=${OMRS_CONFIG_HAS_CURRENT_OPENMRS_DATABASE}
    [ -n "${OMRS_CONFIG_INSTALL_METHOD:-}" ] && OMRS_INSTALL_METHOD=${OMRS_CONFIG_INSTALL_METHOD}
    [ -n "${OMRS_CONFIG_MODULE_WEB_ADMIN:-}" ] && OMRS_MODULE_WEB_ADMIN=${OMRS_CONFIG_MODULE_WEB_ADMIN}

    # Internal paths
    export OMRS_DATA_DIR="$OMRS_HOME/data"
    export OMRS_DISTRO_DIR="$OMRS_HOME/distribution"
    export OMRS_DISTRO_CORE="$OMRS_DISTRO_DIR/openmrs_core"
    export OMRS_DISTRO_MODULES="$OMRS_DISTRO_DIR/openmrs_modules"
    export OMRS_DISTRO_OWAS="$OMRS_DISTRO_DIR/openmrs_owas"
    export OMRS_DISTRO_CONFIG="$OMRS_DISTRO_DIR/openmrs_config"
    export OMRS_DISTRO_FRONTEND="$OMRS_DISTRO_DIR/openmrs_spa"

    export OMRS_MODULES_DIR="$OMRS_DATA_DIR/modules"
    export OMRS_OWA_DIR="$OMRS_DATA_DIR/owa"
    export OMRS_CONFIG_DIR="$OMRS_DATA_DIR/configuration"
    export OMRS_FRONTEND_DIR="$OMRS_DATA_DIR/frontend"

    export OMRS_SERVER_PROPERTIES_FILE="$OMRS_HOME/$OMRS_WEBAPP_NAME-server.properties"
    export OMRS_RUNTIME_PROPERTIES_FILE="$OMRS_DATA_DIR/$OMRS_WEBAPP_NAME-runtime.properties"
}

# 2. Build Project (from startup-dev.sh)
# ----------------------------------
run_build() {
    if [ "${OMRS_BUILD}" == "true" ]; then
        echo "Building the project..."
        ${OMRS_BUILD_CMD} ${OMRS_BUILD_GOALS} ${OMRS_BUILD_ARGS}
        
        # If running in container with source mounted to /openmrs_core
        if [ -d "/openmrs_core/webapp/target" ]; then
            cp -p /openmrs_core/webapp/target/openmrs.war "$OMRS_DISTRO_CORE/openmrs.war"
        fi
    fi
}

# 3. Wait for Services (from startup.sh)
# ----------------------------------
wait_for_services() {
    local WAIT_CMD="${OMRS_HOME}/wait-for-it.sh"
    if [ ! -f "$WAIT_CMD" ]; then WAIT_CMD="./wait-for-it.sh"; fi

    if [ -f "$WAIT_CMD" ]; then
        echo "Waiting for database at ${OMRS_DB_HOSTNAME}:${OMRS_DB_PORT}..."
        bash "$WAIT_CMD" -t 3600 -h "${OMRS_DB_HOSTNAME}" -p "${OMRS_DB_PORT}"

        if [ "${OMRS_SEARCH}" = "elasticsearch" ]; then
            IFS=',' read -a es_uris <<< "${OMRS_SEARCH_ES_URIS}"
            echo "Waiting for ElasticSearch nodes: ${es_uris[*]}"
            for es_uri in "${es_uris[@]}"; do
                host_port=(${es_uri//// })
                bash "$WAIT_CMD" -t 60 "${host_port[1]}"
            done
        fi
    else
        echo "Warning: wait-for-it.sh not found, skipping service wait."
    fi
}

# 4. Preparation and Property Generation (from startup-init.sh)
# ----------------------------------
prepare_environment() {
    echo "Preparing OpenMRS environment..."

    mkdir -p "${OMRS_MODULES_DIR}" "${OMRS_OWA_DIR}" "${OMRS_CONFIG_DIR}" "${OMRS_FRONTEND_DIR}"

    # Load distribution artifacts
    [ -d "$OMRS_DISTRO_MODULES" ] && cp -a "$OMRS_DISTRO_MODULES/." "$OMRS_MODULES_DIR"
    [ -d "$OMRS_DISTRO_OWAS" ] && cp -a "$OMRS_DISTRO_OWAS/." "$OMRS_OWA_DIR"
    [ -d "$OMRS_DISTRO_CONFIG" ] && cp -a "$OMRS_DISTRO_CONFIG/." "$OMRS_CONFIG_DIR"
    [ -d "$OMRS_DISTRO_FRONTEND" ] && cp -a "$OMRS_DISTRO_FRONTEND/." "$OMRS_FRONTEND_DIR"

    # DB Config
    if [[ -z $OMRS_DB || "$OMRS_DB" == "mysql" || "$OMRS_DB" == "mariadb" ]]; then
        OMRS_DB_JDBC_PROTOCOL=${OMRS_DB_JDBC_PROTOCOL:-mysql}
        OMRS_DB_DRIVER_CLASS=${OMRS_DB_DRIVER_CLASS:-com.mysql.jdbc.Driver}
        OMRS_DB_PORT=${OMRS_DB_PORT:-3306}
        OMRS_DB_ARGS="${OMRS_DB_ARGS:-?autoReconnect=true&sessionVariables=default_storage_engine=InnoDB&useUnicode=true&characterEncoding=UTF-8}"
    elif [[ "$OMRS_DB" == "postgresql" ]]; then
        OMRS_DB_JDBC_PROTOCOL=${OMRS_DB_JDBC_PROTOCOL:-postgresql}
        OMRS_DB_DRIVER_CLASS=${OMRS_DB_DRIVER_CLASS:-org.postgresql.Driver}
        OMRS_DB_PORT=${OMRS_DB_PORT:-5432}
    fi
    
    OMRS_DB_URL="${OMRS_DB_URL:-jdbc:${OMRS_DB_JDBC_PROTOCOL}://${OMRS_DB_HOSTNAME}:${OMRS_DB_PORT}/${OMRS_DB_NAME}${OMRS_DB_ARGS}${OMRS_DB_EXTRA_ARGS}}"

    # Write server properties
    cat > "$OMRS_SERVER_PROPERTIES_FILE" << EOF
admin_user_password=${OMRS_ADMIN_USER_PASSWORD}
admin_password_locked=${OMRS_ADMIN_PASSWORD_LOCKED}
auto_update_database=${OMRS_AUTO_UPDATE_DATABASE}
connection.driver_class=${OMRS_DB_DRIVER_CLASS}
connection.username=${OMRS_DB_USERNAME}
connection.password=${OMRS_DB_PASSWORD}
connection.url=${OMRS_DB_URL}
create_database_user=${OMRS_CREATE_DATABASE_USER}
create_tables=${OMRS_CREATE_TABLES}
has_current_openmrs_database=${OMRS_HAS_CURRENT_OPENMRS_DATABASE}
install_method=${OMRS_INSTALL_METHOD}
module_web_admin=${OMRS_MODULE_WEB_ADMIN}
module.allow_web_admin=${OMRS_MODULE_WEB_ADMIN}
property.hibernate.search.backend.type=${OMRS_SEARCH}
property.hibernate.search.backend.analysis.configurer=${OMRS_SEARCH_CONFIG}
property.hibernate.search.backend.uris=${OMRS_SEARCH_ES_URIS}
property.hibernate.search.backend.discovery.enabled=true
EOF

    # Handle Extra Vars
    EXTRA_VARS=(${!OMRS_EXTRA_@})
    if [[ -n "${EXTRA_VARS+x}" ]]; then 
        EXTRA_PROPS=""
        for i in "${EXTRA_VARS[@]}"; do
            var=$(echo "${i#OMRS_EXTRA_}" | tr '[:upper:]' '[:lower:]' | tr '_' '.')
            var=${var//../_}
            EXTRA_PROPS+="${var}=${!i}\n"
        done
        echo -e "$EXTRA_PROPS" > "openmrs-extra.properties"

        if [ -f "$OMRS_RUNTIME_PROPERTIES_FILE" ]; then
            awk -F= '!a[$1]++' "openmrs-extra.properties" "$OMRS_RUNTIME_PROPERTIES_FILE" > openmrs-merged.properties
            mv openmrs-merged.properties "$OMRS_RUNTIME_PROPERTIES_FILE"
        else
            while IFS="" read -r line; do
                [[ -n "$line" ]] && echo "property.$line" >> "$OMRS_SERVER_PROPERTIES_FILE"
            done < "openmrs-extra.properties"
        fi
        rm -f "openmrs-extra.properties"
    fi
}

# 5. Tomcat Execution (from startup.sh)
# ----------------------------------
start_tomcat() {
    TOMCAT_DIR=${TOMCAT_DIR:-"/usr/local/tomcat"}
    if [ ! -d "$TOMCAT_DIR" ]; then
        echo "Error: Tomcat directory not found at $TOMCAT_DIR. Skipping Tomcat startup."
        return 1
    fi

    echo "Clearing Tomcat directories..."
    rm -rf "$TOMCAT_DIR/webapps/"* "$TOMCAT_DIR/work/"* "$TOMCAT_DIR/temp/"*

    echo "Loading WAR..."
    cp -a "$OMRS_DISTRO_CORE/." "$TOMCAT_DIR/webapps/"

    # Setenv
    CATALINA_OPTS="${OMRS_JAVA_MEMORY_OPTS} -DOPENMRS_INSTALLATION_SCRIPT=${OMRS_SERVER_PROPERTIES_FILE} -DOPENMRS_APPLICATION_DATA_DIRECTORY=${OMRS_DATA_DIR}/"
    if [ -n "$OMRS_DEV_DEBUG_PORT" ]; then
        echo "Enabling debugging on port $OMRS_DEV_DEBUG_PORT"
        JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | awk -F '.' '{print $1}')
        if [[ "$JAVA_VERSION" -gt "8" ]]; then
            CATALINA_OPTS="$CATALINA_OPTS -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:${OMRS_DEV_DEBUG_PORT}"
        else
            CATALINA_OPTS="$CATALINA_OPTS -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=${OMRS_DEV_DEBUG_PORT}"
        fi
    fi

    cat > "$TOMCAT_DIR/bin/setenv.sh" << EOF
export JAVA_OPTS="$OMRS_JAVA_SERVER_OPTS"
export CATALINA_OPTS="$CATALINA_OPTS"
EOF

    echo "Starting up OpenMRS..."
    exec "$TOMCAT_DIR/bin/catalina.sh" run
}

# Execution Flow
# ----------------------------------
init_env
run_build
wait_for_services
prepare_environment
start_tomcat
