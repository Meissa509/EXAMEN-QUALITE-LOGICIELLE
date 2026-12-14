*** Settings ***
Library           RequestsLibrary
Library           Collections
Resource          petstore_variables.robot

*** Keywords ***
Init Petstore Session
    Create Session    ${PETSTORE_ALIAS}    ${BASE_URL}    headers=${DEFAULT_HEADERS}

Generate Unique Pet Id
    ${timestamp}=    Evaluate    int(__import__('time').time() * 1000) % 900000000 + 100000000
    RETURN    ${timestamp}

Build Pet Payload
    [Arguments]    ${pet_id}    ${name}    ${status}=available
    ${raw}=    Get File    ${PET_TEMPLATE_FILE}
    ${payload}=    Evaluate    json.loads('''${raw}''')    modules=json
    Set To Dictionary    ${payload}    id=${pet_id}    name=${name}    status=${status}
    RETURN    ${payload}

Create Pet
    [Arguments]    ${payload}    ${expected_status}=200
    ${resp}=    POST On Session    ${PETSTORE_ALIAS}    /pet    json=${payload}    expected_status=${expected_status}
    RETURN    ${resp}

Get Pet
    [Arguments]    ${pet_id}    ${expected_status}=200
    ${resp}=    GET On Session    ${PETSTORE_ALIAS}    /pet/${pet_id}    expected_status=${expected_status}
    RETURN    ${resp}

Update Pet
    [Arguments]    ${payload}    ${expected_status}=200
    ${resp}=    PUT On Session    ${PETSTORE_ALIAS}    /pet    json=${payload}    expected_status=${expected_status}
    RETURN    ${resp}

Delete Pet
    [Arguments]    ${pet_id}    ${expected_status}=200
    ${resp}=    DELETE On Session    ${PETSTORE_ALIAS}    /pet/${pet_id}    expected_status=${expected_status}
    RETURN    ${resp}

Find Pets By Status
    [Arguments]    ${status}    ${expected_status}=200
    &{params}=    Create Dictionary    status=${status}
    ${resp}=    GET On Session    ${PETSTORE_ALIAS}    /pet/findByStatus    params=${params}    expected_status=${expected_status}
    RETURN    ${resp}

Validate Pet Schema
    [Arguments]    ${instance}
    ${schema_raw}=    Get File    ${PET_SCHEMA_FILE}
    Evaluate    jsonschema.validate(instance=${instance}, schema=json.loads('''${schema_raw}'''))    modules=json,jsonschema

Cleanup Pet If Exists
    [Arguments]    ${pet_id}
    Run Keyword And Ignore Error    DELETE On Session    ${PETSTORE_ALIAS}    /pet/${pet_id}    expected_status=any