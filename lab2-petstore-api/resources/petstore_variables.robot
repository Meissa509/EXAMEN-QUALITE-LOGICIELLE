*** Variables ***
${BASE_URL}           https://petstore.swagger.io/v2
${PETSTORE_ALIAS}     petstore
&{DEFAULT_HEADERS}    Content-Type=application/json    Accept=application/json
${PET_TEMPLATE_FILE}  ${CURDIR}${/}..${/}data${/}pet_template.json
${PET_SCHEMA_FILE}    ${CURDIR}${/}..${/}data${/}pet_schema.json