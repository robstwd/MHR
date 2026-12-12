{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes retrieval of a MedicationRequest first-class resource by its document ID. For the shared retrieval flow, authorisation, and NRS/document processing details, refer to [MHR FHIR API Gateway - Get first-class resource](mofFhirGateway_retrieval_firstclass.html).

### Prerequisites

- The client must have a valid IHI for the patient.
- The client must have the document ID of the MedicationRequest to be retrieved.
- The client must be authorised to access the MHR FHIR API Gateway.

### Get MedicationRequest API Inputs

The `identifier` parameter value is the Information Instance Identifier (system `http://ns.electronichealth.net.au/id/information-instance-identifier`) of the MedicationRequest to retrieve, as defined by the [MHR_MedicationRequest_Coexist](StructureDefinition-mhr-medicationrequest-coexist.html) profile.

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.123367005984557655564743516

Authorization: Bearer <JWT-token>
Content-Type: application/fhir+json
Accept: application/fhir+json
X-Request-Id: c2f1a7e4-5b0d-4f3e-8a6b-9d2e7c1f0a34
MHR-Client-User-Id: 8003618233389278
MHR-Client-Id-Type: HPII
MHR-Client-Username: Dr. Frank Devine
```

### API Response

#### Success - MedicationRequest is Found

When a MedicationRequest matching the specified patient identifier and document ID is found, the API returns a Bundle of type `searchset` containing the matching resource. The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "link": [
    {
      "relation": "self",
      "url": "http://<baseUrl>/MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361&identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081&authoredon=ge2026-01-01&authoredon=lt2026-06-01"
    }
  ],
  "entry": [
    {
      "fullUrl": "http://<baseUrl>/MedicationRequest/451245",
      "resource": {
        "resourceType": "MedicationRequest",
        "id": "451245",
        "identifier": [
          {
            "system": "http://ns.electronichealth.net.au/id/information-instance-identifier",
            "value": "2.25.211093360279117420001397522837800873081"
          }
        ],
        <___ TRUNCATED FOR BREVITY ___>
      },
      "search": {
        "mode": "match"
      }
    }
  ]
}
```

The `self` link echoes the request URL (including the query string) exactly as submitted by the client, not a canonicalized form.

#### Success - MedicationRequest is Not Found

When a MedicationRequest matching the specified patient identifier and document ID is not found, the API returns a Bundle of type `searchset` containing no matching resources. A response of `200 OK` is still returned as the search interaction was successfully executed.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 0,
  "link": [
    {
      "relation": "self",
      "url": "http://<baseUrl>/MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361&identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081&authoredon=ge2026-01-01&authoredon=lt2026-06-01"
    }
  ]
}
```

As above, the `self` link echoes the request URL (including the query string) exactly as submitted by the client.

#### Failure

These have not been fully determined and documented at this stage.
