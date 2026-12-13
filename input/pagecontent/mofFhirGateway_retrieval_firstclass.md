{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes the common pattern for retrieving first-class FHIR resources from the MHR FHIR API Gateway. Retrieval is performed using the document ID associated with that resource. 

Resource-specific pages identify the supported resource type, the applicable profile, any resource-specific processing, and examples This retrieval pattern, described below, is applied to each supported resource type with a dedicated page describing any resource-specific examples. Supported resources include:

1. MedicationRequest - refer to [MHR FHIR API Gateway - Get MedicationRequest](mofFhirGateway_retrieval_firstclass_medicationrequest.html)
2. MedicationDispense - refer to [MHR FHIR API Gateway - Get MedicationDispense](mofFhirGateway_retrieval_firstclass_medicationdispense.html)

#### Sequence Diagram

In the following sequence diagram, the common retrieval interactions for first-class FHIR resources is illustrated, showing the flow from the FHIR Client to the MHR FHIR API Gateway, internal processing, and persistence in the MHR National Repository Service (NRS).

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal processing layer
  participant NRS as MHR NRS

  Client->>Gateway: GET /<<resource>>?patient.identifier=<IHI>&identifier=<ResourceIdentifier>
  Gateway->>Processor: Forward request
  alt Resource exists
    Processor->>NRS: Fetch resource
    NRS-->>Gateway: Resource data
    Gateway-->>Client: Success response back to client - 200 OK with Bundle containing the resource
  else Resource not found
    Gateway-->>Client: Success response back to client - 200 OK with empty Bundle
  end
```

#### Overview of Steps

1. The client sends a GET request to the MHR API Gateway with the patient identifier, resource identifier (and any other applicable search parameters) as parameter values.
2. The MHR API Gateway forwards the request to the internal processing layer for further handling.
3. The resource is fetched.
4. If the resource exists, the resource is retrieved from the NRS.
5. The MHR API Gateway responds to the client with a 200 OK status and the resource.
6. If the resource does not exist, the MHR API Gateway responds to the client with a 200 OK status and an empty Bundle.

### Assumptions

The submitting client is assumed to have the necessary authentication and authorisation to perform the retrieval operation - refer to [OAuth Developer Guide for Organisation Access to MHR FHIR APIs](OAuth-Developer-Guide.html) for full details.

Identifier-specific retrieval returns at most one matching resource and does not support pagination. Pagination parameters are for list discovery.

### Search Request

#### Search Request Headers

Refer to the [HTTP header requirements](header-requirements.html) page for details.

#### Search Request Structure

Search requests to the MHR FHIR API Gateway should follow the standard FHIR search conventions. The request URL should include the resource type and any applicable search parameters. For example:

```HTTP
GET /<ResourceType>?[searchParameters]
```

#### Common Search Parameters

The search parameters supported that are common across resource types are as follows. 

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `patient.identifier` | The IHI of the patient for whom to retrieve resources, in `system\|value` form. | [token](https://hl7.org/fhir/R4/search.html#token) | REQUIRED |
| `identifier` | The business identifier of the specific resource instance, in `system\|value` form. | [token](https://hl7.org/fhir/R4/search.html#token) | REQUIRED |

</div>

##### Parameter: `patient.identifier`

The IHI of the patient for whom to retrieve resources. This parameter is required for all search requests.

This **SHALL** take the form of  `<system>|<value>` where:

* `<system>` **SHALL** be the fixed system URI for the IHI identifier `http://ns.electronichealth.net.au/id/hi/ihi/1.0`
* `<value>` is the patient's 16 digit IHI identifier value

An example usage is: 

```HTTP
GET /<ResourceType>?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361
```

##### Parameter: `identifier`

The identifier of the specific resource instance. This parameter is required for all search requests.

This **SHALL** take the form of `<system>|<value>` where:

* `<system>` **SHALL** be the fixed system URI for the resource-specific [Information Instance Identifier](StructureDefinition-mhr-informationinstanceidentifier.html),  `http://ns.electronichealth.net.au/id/information-instance-identifier`
* `<value>` is the actual identifier value.

An example usage is:

```HTTP
GET /<ResourceType>?identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081
```

### Search Response

#### Success

A successful execution of the search interaction will:

* return a `200 OK` HTTP status code.
* return a `Bundle` response body of type `searchset`, containing either:
  * `Bundle.total=0` (zero) total value indicating no records matched the search criteria, i.e. an empty `Bundle`.
  * `Bundle.total=1` indicating that one record matched the search criteria, with the matching resources included in the `Bundle.entry` array.
* include a `Bundle.link` entry with `relation` value `self`, whose `url` echoes the full submitted request URL (including the query string) exactly as submitted by the client, not a canonicalized form.

#### Failure

Details to be determined.

There are a number of failure states that can occur when attempting to retrieve a resource. These include scenarios where there are inconsistencies between repositories, or authorization issues, or multiple matches for a single document ID.

A failed execution of the search interaction will:

* return an appropriate HTTP error status code.
* return an `OperationOutcome` resource describing the error.
