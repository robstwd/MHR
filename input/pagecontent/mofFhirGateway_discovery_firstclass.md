{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes the common pattern for discovering first-class FHIR resources for a patient. Discovery is performed using a standard FHIR search returning a `Bundle` of type `searchset` containing all matching resources for the patient, optionally constrained by other data point such as a date range. Resource-specific pages identify the supported resource type, applicable profile, any resource-specific search parameters, processing, and examples.

This discovery pattern, described below, is applied to each supported resource type, with a dedicated page describing any resource-specific examples.

Supported resources include:

1. MedicationRequest - refer to [MHR FHIR API Gateway - Get MedicationRequest list](mofFhirGateway_discovery_firstclass_medicationrequest.html)
2. MedicationDispense - refer to [MHR FHIR API Gateway - Get MedicationDispense list](mofFhirGateway_discovery_firstclass_medicationdispense.html)

#### Sequence Diagram

In the following sequence diagram, the common discovery interactions for first-class FHIR resources is illustrated, showing the flow from the FHIR Client to the MHR FHIR API Gateway, internal processing, and the persisted content in the MHR National Repository Service (NRS).

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal Processing Layer
  participant NRS as MHR NRS

  Client->>Gateway: GET /<<resource>>?patient.identifier=<IHI>&[other params]
  Gateway->>Processor: Forward request
  Processor->>Processor: Determine resources the caller is authorised to access
  alt Matching resources found
    Processor->>NRS: Fetch matching resources
    NRS-->>Gateway: Resource data
    Gateway-->>Client: Success response back to client - 200 OK with Bundle containing the matching resources
  else No matching resources found
    Gateway-->>Client: Success response back to client - 200 OK with empty Bundle
  end
```

#### Overview of Steps

1. The client sends a GET request to the MHR API Gateway with the patient identifier and, optionally, other parameter values.
2. The MHR API Gateway forwards the request to the internal processing layer for further handling.
3. The internal processing layer determines which resources the caller is authorised to access for the patient.
4. If matching resources are found, they are retrieved from the NRS.
5. The MHR API Gateway responds to the client with a 200 OK status and a Bundle containing the matching resources.
6. If no matching resources are found, the MHR API Gateway responds to the client with a 200 OK status and an empty Bundle.

### Assumptions

#### Authorisation Tokens

The submitting client is assumed to have the necessary authentication and authorisation to perform the upload operation - refer to [OAuth Developer Guide for Organisation Access to MHR FHIR APIs](OAuth-Developer-Guide.html) for full details.

#### Other Assumptions

* Patient resources are not returned in the result Bundle.
* First-class resource searches support pagination. The page size is controlled by `_count`; the continuation parameter is resource-specific: MedicationRequest uses `_offset`, while MedicationDispense uses `_page_token`. Follow the `Bundle.link` with relation `next` rather than constructing a continuation URL.
* If no resources match the search criteria, a `200 OK` response is returned with an empty `Bundle` of type `searchset` (`Bundle.total=0`).

### Search Request

#### Search Request Headers

Refer to the [HTTP header requirements](header-requirements.html) page for details.

#### Search Request structure

Search requests to the MHR FHIR API Gateway should follow the standard FHIR search conventions. The request URL should include the resource type and any applicable search parameters. For example:

```HTTP
GET /<ResourceType>?[searchParameters]
```

#### Common Search Parameters

The search parameters supported that are common across resource types are as follows. 

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `patient.identifier` | The IHI of the patient for whom to list resources. | [token](https://hl7.org/fhir/R4/search.html#token) | REQUIRED |
| `_include` | Resource-specific include parameter to also return related resources, e.g. `MedicationDispense:prescription`. | [string](https://hl7.org/fhir/R4/search.html#string) | OPTIONAL |
| `_count` | Requested result page size, from 1 to 100 (default 20). | [number](https://hl7.org/fhir/R4/search.html#count) | OPTIONAL |

</div>

##### Parameter: `patient.identifier`

The IHI of the patient for whom to list resources. This parameter is required for all search requests.

This **SHALL** take the form of `<system>|<value>` where:

* `<system>` **SHALL** be the fixed system URI for the IHI identifier `http://ns.electronichealth.net.au/id/hi/ihi/1.0`
* `<value>` is the patient's 16 digit IHI identifier value

An example usage is: 

```HTTP
GET /<ResourceType>?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361
```

##### Parameter: `_include`

TBD

##### Parameter: `_count`

`_count` requests the number of matching resources to include on a page. The value **SHALL** be between 1 and 100 inclusive; if omitted, the default is 20. `Bundle.total` reports the number of matches for the search, not the number of entries on the current page. When a response includes a `Bundle.link` with relation `next`, clients **SHALL** follow that URL to continue the search.

The continuation parameter depends on the resource type. MedicationRequest uses `_offset`; MedicationDispense uses the opaque `_page_token` provided in the `next` link. See the resource-specific pages for details. Included resources requested with `_include` do not increase `Bundle.total`.

#### Resource Specific Search Parameters

Resource-specific search parameters **MAY** be used in addition to the common ones. Refer to the relevant resource documentation for the full list of supported search parameters:

* MedicationRequest supports the `authoredon` search parameter - refer to [Get MedicationRequest list interface](mofFhirGateway_discovery_firstclass_medicationrequest.html).
* MedicationDispense supports the `whenhandedover` search parameter - refer to [Get MedicationDispense list interface](mofFhirGateway_discovery_firstclass_medicationdispense.html).

### Search Response

#### Success

A successful execution of the search interaction will:

* return a `200 OK` HTTP status code.
* return a `Bundle` response body of type `searchset`, containing either:
  * `Bundle.total=0` (zero) indicating no records matched the search criteria, i.e. an empty `Bundle`.
  * `Bundle.total=n` indicating that `n` records matched the search criteria, with the matching resources included in the `Bundle.entry` array.

#### Failure

Details to be determined.

A failed execution of the search interaction will:

* return an appropriate HTTP error status code.
* return an `OperationOutcome` resource describing the error.

