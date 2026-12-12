{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes retrieval of a MedicationDispense (dispense) first-class resource by document ID. For the shared retrieval flow, authorisation, and NRS/document processing details, refer to [MHR FHIR API Gateway - Get first-class resource](mofFhirGateway_retrieval_firstclass.html).

### Prerequisites

- The client must have a valid IHI for the patient.
- The client must have the document ID of the MedicationDispense to be retrieved.
- The client must be authorised to access the MHR FHIR API Gateway.

### Get MedicationDispense API Inputs

```HTTP
GET /MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|1.2.36.1.2001.1005.52.20260112.1

Authorization: Bearer <JWT-token>
Content-Type: application/fhir+json
Accept: application/fhir+json
X-Request-Id: c2f1a7e4-5b0d-4f3e-8a6b-9d2e7c1f0a34
MHR-Client-User-Id: 8003618233389278
MHR-Client-Id-Type: HPII
MHR-Client-Username: Dr. Frank Devine
```

### API Response

#### Success - MedicationDispense is Found

When a MedicationDispense matching the specified patient identifier and document ID is found, the API returns a Bundle of type `searchset` containing the matching resource. The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```HTTP
200 OK
```

The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```json
{
  "resourceType": "Bundle",
  "id": "d1174e0a-7f3b-4e1c-9f3a-1e2b3c4d5e6f",
  "type": "searchset",
  "total": 1,
  "link": [
    {
      "relation": "self",
      "url": "http://<baseUrl>/MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361&identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|1.2.36.1.2001.1005.52.20260112.1&whenhandedover=ge2026-01-01&whenhandedover=lt2026-06-01"
    }
  ],
  "entry": [
    {
      "fullUrl": "http://localhost:8000/MedicationDispense/530852",
      "resource": {
        "resourceType": "MedicationDispense",
        "id": "530852",
        "identifier": [
          {
            "system": "http://ns.electronichealth.net.au/id/information-instance-identifier",
            "value": "1.2.36.1.2001.1005.52.20260112.1"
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

#### Success - MedicationDispense is Not Found

When a MedicationDispense matching the specified patient identifier and document ID is not found, the API returns a Bundle of type `searchset` containing no matching resources. A response of `200 OK` is still returned as the search interaction was successfully executed.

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
      "url": "http://<baseUrl>/MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361&identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|1.2.36.1.2001.1005.52.20260112.1&whenhandedover=ge2026-01-01&whenhandedover=lt2026-06-01"
    }
  ]
}
```

As above, the `self` link echoes the request URL (including the query string) exactly as submitted by the client.

#### Failure

These have not been fully determined and documented at this stage.

