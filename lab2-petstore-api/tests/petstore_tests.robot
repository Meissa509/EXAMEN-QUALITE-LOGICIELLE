*** Settings ***
Library           OperatingSystem
Library           Collections
Resource          ../resources/petstore_keywords.robot
Suite Setup       Init Petstore Session

*** Test Cases ***
Étape 1 - Scénario CRUD nominal complet sur /pet
    [Tags]    crud    smoke    api
    ${pet_id}=    Generate Unique Pet Id
    [Teardown]    Cleanup Pet If Exists    ${pet_id}

    # 1. Créer
    ${create_payload}=    Build Pet Payload    ${pet_id}    Rex_M1GL    available
    ${create_resp}=    Create Pet    ${create_payload}    200
    ${created_body}=    Set Variable    ${create_resp.json()}
    Should Be Equal As Integers    ${created_body}[id]        ${pet_id}
    Should Be Equal               ${created_body}[name]      Rex_M1GL
    Should Be Equal               ${created_body}[status]    available

    # 2. Lire
    ${get_resp}=    Get Pet    ${pet_id}    200
    ${fetched_body}=    Set Variable    ${get_resp.json()}
    Should Be Equal As Integers    ${fetched_body}[id]        ${pet_id}
    Should Be Equal               ${fetched_body}[name]      Rex_M1GL
    Should Be Equal               ${fetched_body}[status]    available

    # 3. Mettre à jour
    ${update_payload}=    Build Pet Payload    ${pet_id}    Rex_Updated    sold
    ${update_resp}=    Update Pet    ${update_payload}    200
    ${updated_body}=    Set Variable    ${update_resp.json()}
    Should Be Equal               ${updated_body}[name]      Rex_Updated
    Should Be Equal               ${updated_body}[status]    sold

    ${verify_update_resp}=    Get Pet    ${pet_id}    200
    ${verified_body}=    Set Variable    ${verify_update_resp.json()}
    Should Be Equal               ${verified_body}[name]     Rex_Updated
    Should Be Equal               ${verified_body}[status]   sold

    # 4. Supprimer
    Delete Pet    ${pet_id}    200

    # 5. Vérifier suppression (404 + "Pet not found")
    ${after_del_resp}=    Get Pet    ${pet_id}    404
    ${after_del_text}=    Set Variable    ${after_del_resp.text}
    Should Contain    ${after_del_text}    Pet not found

Étape 2A - Cas négatif : ID inexistant
    [Tags]    negative    api
    ${missing_id}=    Set Variable    999999888777
    ${resp}=    Get Pet    ${missing_id}    expected_status=any
    Log    Contrat Swagger attendu: 404 | Code obtenu: ${resp.status_code} | Corps: ${resp.text}    console=yes
    Should Be Equal As Integers    ${resp.status_code}    404

Étape 2B - Cas négatif : ID non numérique
    [Tags]    negative    api
    ${resp}=    Get Pet    abc-non-numerique    expected_status=any
    Log    Contrat Swagger attendu: 400 | Code obtenu: ${resp.status_code} | Corps: ${resp.text}    console=yes
    Should Be Equal As Integers    ${resp.status_code}    400

Étape 2C - Cas négatif : JSON malformé sur POST /pet
    [Tags]    negative    api
    ${bad_json}=    Set Variable    {"id": "pas_un_entier", "name": "BrokenJson"
    ${resp}=    POST On Session    ${PETSTORE_ALIAS}    /pet    data=${bad_json}    expected_status=any
    Log    Contrat Swagger attendu: 400/405/500 | Code obtenu: ${resp.status_code} | Corps: ${resp.text}    console=yes
    Should Be True    ${resp.status_code} >= 400

Étape 2D - Cas négatif : Statut invalide sur GET /pet/findByStatus
    [Tags]    negative    api
    ${resp}=    Find Pets By Status    statut_invalide_xyz    expected_status=any
    Log    Contrat Swagger attendu: 400 | Code obtenu: ${resp.status_code} | Corps: ${resp.text}    console=yes
    Should Be Equal As Integers    ${resp.status_code}    400

Étape 2E - Cas négatif : Suppression d'un animal déjà supprimé
    [Tags]    negative    api
    ${pet_id}=    Generate Unique Pet Id
    [Teardown]    Cleanup Pet If Exists    ${pet_id}
    ${payload}=    Build Pet Payload    ${pet_id}    ToDeleteTwice    available
    Create Pet    ${payload}    200
    Delete Pet    ${pet_id}    200
    ${second_del}=    Delete Pet    ${pet_id}    expected_status=any
    Log    Contrat Swagger attendu: 404 | Code obtenu: ${second_del.status_code} | Corps: ${second_del.text}    console=yes
    Should Be Equal As Integers    ${second_del.status_code}    404

Étape 3 - Validation du contrat JSON sur GET /pet/{petId}
    [Tags]    contract    api
    ${pet_id}=    Generate Unique Pet Id
    [Teardown]    Cleanup Pet If Exists    ${pet_id}
    ${payload}=    Build Pet Payload    ${pet_id}    SchemaPet    pending
    Create Pet    ${payload}    200
    ${resp}=    Get Pet    ${pet_id}    200
    ${body}=    Set Variable    ${resp.json()}
    Validate Pet Schema    ${body}