{% include status-progress.md status="wip" %}

### Overview

This page describes the MedicationDispense-specific requirements and examples for uploading to the MHR FHIR API Gateway. The common request, validation, persistence, and response pattern for first-class resources is described in [Upload first-class resource interface](mofFhirGateway_upload_firstclass.html).

### MedicationDispense upload inputs

The request **SHALL** use the common first-class upload interaction and submit a single `MedicationDispense` that conforms to the [MHR_MedicationDispense_Coexist](StructureDefinition-mhr-medicationdispense-coexist.html) profile.

For example:

```HTTP
POST <base>/MedicationDispense
Authorization: Bearer <JWT-token>
Content-Type: application/fhir+json
Accept: application/fhir+json
X-Request-Id: c2f1a7e4-5b0d-4f3e-8a6b-9d2e7c1f0a34
MHR-Client-User-Id: 8003618233389278
MHR-Client-Id-Type: HPII
MHR-Client-Username: Dr. Frank Devine
```

{% fragment MedicationDispense/medicationdispense-lipitor-example-1 JSON %}

### MedicationDispense-specific processing

The API Gateway instigates validation of the submitted resource against `MHR_MedicationDispense_Coexist`, including terminology requirements, as described in the common upload pattern. 

### MedicationDispense-specific outputs

#### Validation failure

A validation failure is returned as an `OperationOutcome`. For example, the following illustrative response reports a missing mandatory `subject` element and an unknown code for `status`. The HTTP status shown is provisional; confirm the status-code mapping in the common upload contract.

```HTTP
HTTP/1.1 422 Unprocessable Entity
Content-Type: application/fhir+json
```

{% fragment OperationOutcome/medicationdispense-validate-failure JSON %}

#### Resource creation success

Following successful validation and successful creation, the submitted `MedicationDispense` is persisted with associated `DocumentReference` and `Provenance` resources. The contained `Medication` resource is not separately persisted. The response follows the common first-class upload contract; this example shows the created MedicationDispense's public URL in the `Location` header.

```HTTP
HTTP/1.1 201 Created
Location: https://<base>/MedicationDispense/00000002/_history/1
```

{% fragment OperationOutcome/medicationdispense-create-success JSON %}

#### Resource creation failure

If creation fails, the API Gateway returns an HTTP error and an `OperationOutcome` according to the common first-class upload contract. The status code and failure behavior shown here are provisional pending confirmation with architects and engineers.

```HTTP
HTTP/1.1 500 Internal Server Error
Content-Type: application/fhir+json
```

{% fragment OperationOutcome/medicationdispense-create-failure JSON %}
