{% include table-styles.txt %}

### Introduction

The My Health Record (MHR) FHIR server is an OAuth 2.0 resource server requiring valid OAuth 2.0 access tokens presented by a client to access its APIs. The MHR access tokens are issued by the MHR Authorisation Service, which implements an OAuth 2.0 authorization server.

This document provides guidance for developers to consume the OAuth APIs using the OAuth 2.0 client_credentials grant as described in [section 1.3.4 of RFC 6749](https://datatracker.ietf.org/doc/html/rfc6749#section-1.3.4). The client_credentials grant supports authentication of a client, which is an instance of a conformant software product that an organisation uses to interact (via B2B transactions) with the MHR system.

An access token represents the permissions that the MHR Authorisation Service determines for the OAuth 2.0 client at the time when the access token is requested. A client must

- use a [Conformant Software](#conformant-software) that has achieved the relevant conformance status.
- be a confidential client that is registered with the MHR Authorisation Service following the Dynamic Client Registration protocol as described in [RFC 7591](https://datatracker.ietf.org/doc/html/rfc7591).
- authenticate using a trusted certificate as described in [RFC 8705](https://datatracker.ietf.org/doc/html/rfc8705). Note that the current trusted certificates are issued by the National Authentication Service for Health ([NASH](#nash-certificate)).

### Conformant Software

A client seeking registration must use a software product that has achieved the relevant conformance status and recorded within the Register of Conformance.

### NASH Certificate

To connect to the MHR OAuth 2.0 and FHIR APIs, either of the following types of NASH certificate can be used.

- HPI-O NASH certificate - issued to a Healthcare Provider Organisation
- CSP NASH certificate - issued to a Contracted Service Provider.

These APIs may accept other types of NASH certificates in the future.

Please refer to [Services Australia: Apply for a NASH Certificate](https://www.servicesaustralia.gov.au/apply-for-national-authentication-service-for-health-nash?context=20) for further information and process to obtain NASH certificates.

#### When to use HPI-O NASH Certificate?

If the conformant client is operated by an entity registered as a MHR Healthcare Provider Organisation, then the client will

- use CIS as the value for client system type data item,
- use the Healthcare Provider Organisation's HPI-O NASH certificate for Dynamic Client Registration and access token request.

#### When to use CSP NASH Certificate?

If the conformant client is operated by an entity registered as a MHR Contracted Service Provider, then the client will

- use CSP as the value for client system type data item,
- use Contracted Service Provider’s CSP NASH certificate for Dynamic Client Registration and access token request.

A MHR Healthcare Provider Organisation or Contracted Service Provider can be registered with the Healthcare Identifiers (HI) Service. Please refer to [this page](https://implementer.digitalhealth.gov.au/resources/services/healthcare-identifiers-service-hi) for further information.

### Dynamic Client Registration

A client must submit a dynamic client registration request to the MHR Authorisation Service to register its client details and obtain a client_id.

The client_id is then used to identify the client to MHR Authorisation Service in subsequent access token requests.

Dynamic client registration requires that the client must authenticate by presenting a trusted certificate, which is currently issued by NASH. The client must support TLS version 1.3 or later.

#### Initial Registration

The following diagram shows the high-level sequence of dynamic client registration.

```mermaid
sequenceDiagram
    autonumber
    participant Client
    participant MHR Authorisation Service
    participant CRL
    participant Register of Conformance
    participant Participation Database
    Client ->> Client: Generate dynamic client registration request
    Client ->> MHR Authorisation Service: Post dynamic client registration request using mTLS
    MHR Authorisation Service ->> CRL: Check client certificate not revoked
    MHR Authorisation Service ->> Register of Conformance: Check conformance status of software used by client
    MHR Authorisation Service ->> Participation Database: Check organisation participation status
    MHR Authorisation Service ->> MHR Authorisation Service: Generate client_id and record registration details
    MHR Authorisation Service ->> Client: Return client_id
```

The sequence has the following steps:

**Step 1**:  The client generates a dynamic client registration request with registration content in a JSON payload.

**Registration Parameters**

<div class="mhr-styled-table" markdown="1">

| Parameter | Optionality | Details |
| --- | --- | --- |
|`client_name` |Optional |Human-readable name of the client to be presented to the user. |
|`client_system_type` |Mandatory  |Type of client system.<br> Current supported values are <br>- “CIS” (Clinical Information System) if the client is registered for a healthcare provider organisation,<br> - or “CSP” (Contracted Service Provider) if the client is registered for a Contracted Service Provider.<br> Additional values may be permitted in the future.|
|`token_endpoint_auth_method` |Mandatory  |Fixed: set to “tls_client_auth”|
|`grant_types`  |Mandatory  |JSON array fixed to `["client_credentials"]` |
|`tls_client_auth_subject_dn` |Mandatory  |A string representation -- as defined in [RFC4514](https://datatracker.ietf.org/doc/html/rfc4514) -- of the expected subject distinguished name of the certificate that the OAuth client will use in mutual-TLS authentication.|
|`software_id`  |Mandatory  |A string issued by the Register of Conformance that identifies the conformant software product, “software_id” remains the same across instances of the client application|
|`software_version` |Mandatory  |Version identifier for the client application identified by “software_id”.|
|`platform` |Mandatory |A string that identifies the Operating System or the technology platform (a Server Software name and version) in which a client is deployed, configured, secured and managed. |
|`digital_health_system`  |Mandatory  |A string indicating which digital health system the client requires access to. Fixed to “system.mhr.b2b.v2”.|
|`scope`  |Mandatory  |A single string containing a space-separated list of scopes that the client is registering for. The scope values presented in the request cannot exceed the scope recorded for the software product in the Register of Conformance. |

</div>

 **Example Request**

```HTTP
POST /register HTTP/1.1
Content-Type: application/json
Host: auth.mhr.digitalhealth.gov.au

{
  "client_name": "Good Health Clinic PMS",
  "client_system_type": "CIS",
  "token_endpoint_auth_method": "tls_client_auth",
  "grant_types": ["client_credentials"],
  "tls_client_auth_subject_dn": "C=AU,O=GOV,OU=Humanservices,CN=general.8003621566701325.id.electronichealth.net.au",
  "software_id": "4405e420-a099-4c34-a0d2-f6cde1dba732",
  "software_version": "1.2.1",
  "platform": "Windows Server 2025",
  "digital_health_system": "system.mhr.b2b.v2",
  "scope": "MedicationRequest.scrud"
}
```

**Step 2**: The client sends the dynamic client registration request to the MHR Authorisation Service registration endpoint using an HTTP POST and presents a client NASH certificate for mTLS.

**Step 3**:  The MHR Authorisation Service validates the client’s NASH certificate and checks it against the Certificate Revocation List (CRL).

**Step 4**:  The MHR Authorisation Service checks the software product details provided in the dynamic client registration request against the Register of Conformance to ensure the software product is conformant for accessing the MHR APIs. The MHR Authorisation Service checks that the scope presented in the request does not exceed the scope recorded for the software product in the Register of Conformance.

**Step 5**:  The MHR Authorisation Service checks the MHR participation status of the organisation seeking registration for the client.

**Step 6**:  The MHR Authorisation Service generates a `client_id` and records it with the registration details.

**Step 7**:  The MHR Authorisation Service returns the `client_id` to the client.

**Example Response**

```HTTP
HTTP/1.1 201 Created
Content-Type: application/json

{
  "client_id":"20d26a7d-4398-4f95-8897-8c154907e817",
  "client_name": "Good Health Clinic PMS",
  "registration_client_uri":"https://auth.mhr.digitalhealth.gov.au/register/20d26a7d-4398-4f95-8897-8c154907e817",
  "registration_access_token":"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "software_developer":"Good GP Software Company",
  "software_id":"4405e420-a099-4c34-a0d2-f6cde1dba732",
  "software_system":"Good GP Software",
  "software_version":"1.2.1",
  "client_system_type":"CIS",
  "platform":"Windows Server 2025",
  "digital_health_system": "system.mhr.b2b.v2",
  "scope": "MedicationRequest.scrud"
}
```

- `client_id` is the OAuth 2.0 client identifier string. It is unique to the registered client within the MHR Authorisation Service.
- `registration_client_uri` is a string containing the fully qualified URL for the client configuration endpoint, which can be used to read/modify/cancel client registration.
- `registration_access_token` is a string containing the access token to be used at the client configuration endpoint.

#### Read Registration

Upon successful completion of a client registration, the client can read the registration information by issuing a GET operation against the endpoint in `registration_client_uri` and using `registration_access_token` as authorisation. This operation requires the client's certificate for mTLS.

**Example Request**

```HTTP
GET /register/20d26a7d-4398-4f95-8897-8c154907e817 HTTP/1.1
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Accept: application/json
Host: auth.mhr.digitalhealth.gov.au
```

#### Modify Registration

After a successful client registration, the client may modify the registration by issuing a PUT operation against the endpoint in `registration_client_uri` and using `registration_access_token` as authorisation. Only `client_name` and `scope` can be modified. This operation requires the client's certificate for mTLS.

**Example Request**

```HTTP
PUT /register/20d26a7d-4398-4f95-8897-8c154907e817 HTTP/1.1
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Accept: application/json
Content-Type: application/json
Host: auth.mhr.digitalhealth.gov.au

{
  "client_id": "20d26a7d-4398-4f95-8897-8c154907e817",
  "client_name": "Better Health Clinic PMS",
  "client_system_type": "CIS",
  "token_endpoint_auth_method": "tls_client_auth",
  "grant_types": ["client_credentials"],
  "tls_client_auth_subject_dn": "C=AU,O=GOV,OU=Humanservices,CN=general.8003621566701325.id.electronichealth.net.au",
  "software_id": "4405e420-a099-4c34-a0d2-f6cde1dba732",
  "software_version": "1.2.1",
  "platform": "Windows Server 2025",
  "digital_health_system": "system.mhr.b2b.v2",
  "scope": "MedicationRequest.scrud MedicationDispense.scrud"
}
```

#### Cancel Registration

To cancel an existing registration, the client  issues a DELETE operation against the endpoint in `registration_client_uri` and using `registration_access_token` as authorisation. This operation requires the client's certificate for mTLS.

**Example Request**

```HTTP
DELETE /register/20d26a7d-4398-4f95-8897-8c154907e817 HTTP/1.1
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Accept: application/json
Host: auth.mhr.digitalhealth.gov.au
```

### Access Token Request

The access token request requires the registered client to present a certificate that has the same common name as the certificate used for dynamic client registration.

Client certificate renewal does not require the client to be re-registered, as long as the renewed certificate has the same common name. The client must support TLS version 1.3 or later.

The following diagram shows the high-level sequence of access token request.

```mermaid
sequenceDiagram
    autonumber
    participant Client
    participant MHR Authorisation Service
    participant CRL
    participant Register of Conformance
    participant Participation Database
    Client ->> Client: Generate token request
    Client ->> MHR Authorisation Service: Post token request using mTLS
    MHR Authorisation Service ->> CRL: Check client certificate not revoked
    MHR Authorisation Service ->> Register of Conformance: Check conformance status of software used by client
    MHR Authorisation Service ->> Participation Database: Check participation status
    MHR Authorisation Service ->> MHR Authorisation Service: Determine token scope
    MHR Authorisation Service ->> MHR Authorisation Service: Generate JWT access token
    MHR Authorisation Service ->> Client: Return access token
```

The sequence has the following steps:

**Step 1**: The client generates a token request which includes the following parameters.

**Token Request Parameters**

<div class="mhr-styled-table" markdown="1">

|Parameter  |Optionality  |Details  |
| --- | --- | --- |
|`client_id`  |Mandatory  |The `client_id` assigned by the MHR Authorisation Service upon successful client registration|
|`grant_type` |Mandatory  |Fixed: set to “client_credentials”|
|`accessing_org_id` |Mandatory  |The identifier of the organisation that is accessing the MHR system. <br> If the client is registered for a Healthcare Provider Organisation (`client_system_type` = CIS), then the organisation identifier in this parameter must match the organisation identifier in the client certificate.<br> If the client is registered for a Contracted Service Provider (`client_system_type` = CSP), the organisation identifier in this parameter will be a HPI-O, while the organisation identifier in the client certificate will be the CSP number. The MHR Authorisation Service will verify if the CSP can act on behalf of the accessing organisation before issuing an access token. Note that a Healthcare Provider Organisation can link their HPI-O to a CSP for accessing the MHR system via the Health Professional Online Service.|
|`accessing_org_name` |Mandatory  |The name of the organisation associated with `accessing_org_id`.|
|`alternate_org_name` |Optional |Alternate name of the accessing organisation.|
|`digital_health_system` |To be confirmed |Identifies the digital health system for which access is requested. The example uses `system.mhr.b2b.v2`; the token endpoint requirement is pending confirmation.|
|`scope`  |Mandatory  |Scope reflecting the requested access to the MHR system. The scope in the access token request cannot exceed the scope registered for the client. |

</div>

**Example Request**

```http
POST /token HTTP/1.1
Content-Type: application/x-www-form-urlencoded
Host: auth.mhr.digitalhealth.gov.au

client_id=20d26a7d-4398-4f95-8897-8c154907e817&grant_type=client_credentials&accessing_org_id=8003621566701325&accessing_org_name=Good%20Health%20Clinic&digital_health_system=system.mhr.b2b.v2&scope=MedicationRequest.scrud%20MedicationDispense.scrud
```

The `.scrud` scopes shown in the examples are illustrative; their relationship to the gateway's advertised interactions requires confirmation.

**Step 2**: The client sends the token request to the MHR Authorisation Service using an HTTP POST and presents a client NASH certificate for mTLS.

**Step 3**:  The MHR Authorisation Service validates the client’s NASH certificate and checks it against the Certificate Revocation List.

**Step 4**:  The MHR Authorisation Service checks the software product details registered for the client against the Register of Conformance to ensure the software product remains conformant since registration.

**Step 5**:  The MHR Authorisation Service checks the participation status of the accessing organisation including its relationship with a CSP if the client is registered for a CSP.

**Step 6**:  The MHR Authorisation Service determines the scope to be included in the access token. If the requested scope does not exceed the scope registered for the client, then the requested scope will be included in the access token.

**Step 7**:  The MHR Authorisation Service generates a JWT access token and signs it using its private key.

**Step 8**:  The MHR Authorisation Service returns the access token to the client.

**Access Token Response**

The successful access token response will contain the following details:

<div class="mhr-styled-table" markdown="1">

|Parameter  |Optionality  |Details|
| --- | --- | --- |
|`access_token` |Mandatory  |The MHR Authorisation Service generated JWT|
|`token_type` |Mandatory  |Fixed: set to “Bearer”|
|`expires_in` |Mandatory  |The lifetime in seconds of the access token. Not more than 3600 seconds (60 minutes)|

</div>

**Access Token JWT Structure**

***Header***

<div class="mhr-styled-table" markdown="1">

|Parameter  |Optionality  |Details|
| --- | --- | --- |
|`alg`  |Mandatory  |Algorithm: The JWA algorithm used for signing the authentication JWT- must be: RS256|
|`typ`  |Mandatory  |Type: Fixed value: JWT|
|`kid`  |Mandatory  |Key identifier to pick the MHR Authorisation Service public key from JWKS for signature validation.|

</div>

***Payload***

<div class="mhr-styled-table" markdown="1">

|Parameter  |Optionality  |Details|
| --- | --- | --- |
|`iss`  |Mandatory  |Issuer: URL of the token endpoint. |
|`iat`  |Mandatory  |Issued at time for the access token, expressed in seconds since the "Epoch" (1970-01-01T00:00:00Z UTC).|
|`exp`  |Mandatory  |Expiration time integer for the access token, expressed in seconds since the "Epoch" (1970-01-01T00:00:00Z UTC). This time shall be no more than 3600 seconds ahead of the iat value.|
|`jti`  |Mandatory  |A nonce string value that uniquely identifies this JWT.|
|`digital_health_system` |Mandatory |Fixed to "system.mhr.b2b.v2".|
|`client_id`  |Mandatory  |The client_id issued by the MHR Authorisation Service to the client upon successful registration|
|`software_developer` |Mandatory |The software developer organisation (vendor). |
|`software_system` |Mandatory |The name of the software system (product). |
|`software_version` |Mandatory |The version of the software. |
|`platform` |Mandatory |The Operating System or the technology platform (a Server Software name and version) in which a client is deployed, configured, secured and managed. |
|`client_system_type` |Mandatory  |Type of client system. Current supported values are “CIS” if the client is registered for a Healthcare Provider Organisation, or “CSP” if the client is registered for a Contracted Service Provider. <br> Additional values may be permitted in the future.|
|`client_certificate_cn`  |Mandatory  |The common name of the client certificate.|
|`cnf.x5t#S256` |Mandatory  |The JWT certificate thumbprint confirmation as specified in [RFC 8705](https://datatracker.ietf.org/doc/html/rfc8705). E.g. <pre><code>"cnf":{"x5t#S256": "bwcK0esc3ACC3DB2Y5_lESsXE8o9ltc05O89jdN-dg2"}</code></pre> This will allow a resource server to check the access token against the mTLS certificate presented by the client, mitigating the token replay risk.|
|`accessing_org_id` |Mandatory  |The identifier of the organisation that is accessing the MHR system. |
|`accessing_org_name` |Mandatory  |The name of the organisation associated with accessing_org_id.|
|`alternate_org_name` |Optional |Alternate name of the accessing organisation.|
|`scope`  |Mandatory  |Scope reflecting the authorised access granted to the client.|

</div>

***Signature***

- The JWT is signed using the MHR Authorisation Service private key and assembled using JWS compact serialisation as per [RFC 7515](https://datatracker.ietf.org/doc/html/rfc7515).
- Computed over base64url(header) + "." + base64url(payload) using the private key corresponding to kid.

### Using An Access Token

After obtaining an access token, the client can access the MHR FHIR APIs by presenting the access token and the client’s NASH certificate for mTLS.
