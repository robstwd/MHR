{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes the common pattern for discovering document-style clinical content for a patient. Discovery is performed using a standard FHIR search of `DocumentReference`, returning a `Bundle` of type `searchset` containing all matching DocumentReference instances for the patient, optionally constrained by other data points such as a date range or document type.

Unlike document-content retrieval, which returns the full, immutable document Bundle, discovery only returns the lightweight DocumentReference metadata needed to decide which documents to retrieve - refer to [MHR FHIR API Gateway - Get document](mofFhirGateway_retrieval_document.html) for retrieval of a specific document once discovered.

#### Sequence Diagram

In the following sequence diagram, the discovery interactions for document-style content is illustrated, showing the flow from the FHIR Client to the MHR FHIR API Gateway, internal processing, and the persisted content in the MHR National Repository Service (NRS).

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal Processing Layer
  participant NRS as MHR NRS

  Client->>Gateway: GET /DocumentReference?patient.identifier=<IHI>&[other params]
  Gateway->>Processor: Forward request
  Processor->>Processor: Determine documents the caller is authorised to access
  alt Matching documents found
    Processor->>NRS: Fetch matching DocumentReference entries
    NRS-->>Gateway: DocumentReference data
    Gateway-->>Client: Success response back to client - 200 OK with Bundle containing the matching DocumentReference resources
  else No matching documents found
    Gateway-->>Client: Success response back to client - 200 OK with empty Bundle
  end
```

##### Overview of Steps

1. The client sends a GET request to the MHR API Gateway for `DocumentReference` with the patient identifier and, optionally, other parameter values.
2. The MHR API Gateway forwards the request to the internal processing layer for further handling.
3. The internal processing layer determines which DocumentReference entries the caller is authorised to access for the patient.
4. If matching DocumentReference entries are found, they are retrieved from the NRS.
5. The MHR API Gateway responds to the client with a 200 OK status and a Bundle containing the matching DocumentReference resources.
6. If no matching DocumentReference entries are found, the MHR API Gateway responds to the client with a 200 OK status and an empty Bundle.

### Assumptions

#### Authorisation Tokens

The submitting client is assumed to have the necessary authentication and authorisation to perform the discovery operation - refer to [OAuth Developer Guide for Organisation Access to MHR FHIR APIs](OAuth-Developer-Guide.html) for full details.

#### Other Assumptions

* Documents that have been logically removed (see [MHR FHIR API Gateway - Logical Removal Interfaces](mofFhirGateway_removal.html)) are excluded from ordinary discovery results unless explicitly requested. The precise mechanism for this is to be confirmed.
* Pagination for document (`DocumentReference`) discovery is to be confirmed; first-class resource pagination is described separately.
* If no DocumentReference entries match the search criteria, a `200 OK` response is returned with an empty `Bundle` of type `searchset` (`Bundle.total=0`).

### Search Request

#### Search Request Headers

Refer to the [HTTP header requirements](header-requirements.html) page for details.

#### Search Request Structure

Search requests to the MHR FHIR API Gateway should follow the standard FHIR search conventions. For example:

```HTTP
GET /DocumentReference?[searchParameters]
```

#### Search Parameters

The search parameters supported are as follows.

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `patient` | The patient for whom to list documents, referenced by IHI. | [reference](https://hl7.org/fhir/R4/search.html#reference) | REQUIRED |
| `type` | The LOINC (or other) document type code to filter by. | [token](https://hl7.org/fhir/R4/search.html#token) | OPTIONAL |
| `date` | Optional date bound when retrieving a list of documents. | [date](https://hl7.org/fhir/R4/search.html#date) | OPTIONAL |
| `status` | The DocumentReference status to filter by, for example `current`. | [token](https://hl7.org/fhir/R4/search.html#token) | OPTIONAL |

</div>

##### Parameter: `patient`

The patient for whom to list documents. This parameter is required for all search requests.

An example usage is:

```HTTP
GET /DocumentReference?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361
```

##### Parameter: `type`

TBD - the applicable terminology for document types is to be confirmed.

##### Parameter: `date`

Refer to the [R4 FHIR specification](https://hl7.org/fhir/R4/search.html#date) for usage regarding the `date` search parameter and its supported prefixes.

##### Parameter: `status`

TBD - how logically removed documents are represented in `DocumentReference.status` (or a related extension) is to be confirmed; see [MHR FHIR API Gateway - Logical Removal Interfaces](mofFhirGateway_removal.html).

### Search Response

#### Success

A successful execution of the search interaction will:

* return a `200 OK` HTTP status code.
* return a `Bundle` response body of type `searchset`, containing either:
  * `Bundle.total=0` (zero) indicating no documents matched the search criteria, i.e. an empty `Bundle`.
  * `Bundle.total=n` indicating that `n` documents matched the search criteria, with the matching `DocumentReference` resources included in the `Bundle.entry` array.

#### Failure

Details to be determined.

A failed execution of the search interaction will:

* return an appropriate HTTP error status code.
* return an `OperationOutcome` resource describing the error.
