{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes the common pattern for uploading document-style clinical content to the MHR FHIR API Gateway as a complete FHIR Clinical Document, following the architecture defined by the [HL7 International FHIR Clinical Documents Implementation Guide](http://hl7.org/fhir/uv/fhir-clinical-document). The document itself is a FHIR `Bundle` of type `document`, whose first entry is a Composition resource indexing the remaining clinical content entries.

The uploading client shall post the FHIR `Bundle` of type `document` to the MHR FHIR API Gateway to the Bundle endpoint and that Bundle is stored in the MHR National Repository Service (NRS). The MHR system will generate a corresponding `DocumentReference` resource to represent the uploaded document in the registry as well as extract (as yet unspecified) clinical resources from the submitted Bundle. The MHR system will also maintain the linkage between the `DocumentReference` and the original document Bundle with a generated Provenance resource.

> **Supersede/versioning of an existing document Bundle is currently out of scope of this page and is to be confirmed.**

### Assumptions

The submitting client is assumed to have the necessary authentication and authorisation to perform the upload operation - refer to [OAuth Developer Guide for Organisation Access to MHR FHIR APIs](OAuth-Developer-Guide.html) for full details.

### Upload Process for Newly Submitted Document Bundles

#### Sequence Diagram

In the following highly simplified sequence diagram, the common upload interactions for document-style content is illustrated, showing the flow from the FHIR Client to the MHR FHIR API Gateway, internal processing, and persistence in the MHR National Repository Service (NRS).

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal processing layer
  participant NRS as MHR NRS

  Client->>Gateway: POST /Bundle (Bundle of type `document`) 
  Gateway->>Processor: Send for processing
  alt Processing succeeds
    Processor->>Processor: Create DocumentReference resource
    Processor->>Processor: Extract individual clinical resources
    Processor->>Processor: Create Provenance resource
    Processor->>NRS: Resources sent for persistence (Bundle, DocRef, extracted resources and Provenance)
    NRS->>NRS: Persist artefacts
    NRS-->>Gateway: Persistence result
    Gateway-->>Client: Success response 201 back to client with OperationOutcome
  else Processing fails
    Gateway-->>Client: Error response with OperationOutcome
  end
```

#### Overview of Steps

1. The FHIR Client sends a `POST` request to the MHR API Gateway base URL with a FHIR `document`.
2. The MHR API Gateway sends the transaction for internal processing.
3. The internal processing layer generates a DocumentReference instance based on the submitted document Bundle.
4. The internal processing layer extracts the individual clinical resources from the document Bundle.
5. The internal processing layer generates a Provenance instance, with `target` as all extracted resources and `entity.source` as the DocumentReference.
6. The internal processing layer forwards the resource set as a Bundle of type `transaction` (document Bundle, DocumentReference, extracted resources and Provenance) to the MHR NRS for persistence.
7. The MHR NRS persists the artefacts.
8. The MHR NRS returns the persistence result to the MHR API Gateway.
9. The MHR API Gateway returns a `201 Created` response with an `OperationOutcome` when the submission is successful.
10. When processing fails, the MHR API Gateway returns an error response to the submitting client with an `OperationOutcome`.

### Inputs

The uploading client **SHALL** send a FHIR `document` Bundle in the request body and include the HTTP headers required by the interface.

#### HTTP Method

The uploading client **SHALL** use the `POST` HTTP method to submit the Bundle to the MHR API Gateway Bundle endpoint URL.

```
POST <external-base-url>/Bundle
```

#### HTTP Headers

Refer to the [HTTP header requirements](header-requirements.html) page for details.

#### Request Body

The body **SHALL** contain a `Bundle` resource of type `document`. Its first entry **SHALL** be a `Composition` resource.

### Outputs

The MHR API Gateway **SHALL** return a `201 Created` response with an `OperationOutcome` resource when the submission is successful. In case of processing failure, it **SHALL** return an appropriate error response with an `OperationOutcome`.

### Example

#### Step 1: Submit the document

The Bundle identifier system in this example is illustrative; the MHR document Bundle business identifier system remains to be confirmed.

**Request:**

```HTTP
POST /Bundle
Authorization: Bearer <access-token>
Content-Type: application/fhir+json
MHR-Client-User-Id: 8003616566719020
MHR-Client-Id-Type: HPII
MHR-Client-Username: Dr Sarah Jones
```

**Request Body:**

```json
{
  "resourceType": "Bundle",
  "type": "document",
  "identifier": {
    "system": "urn:ietf:rfc:3986",
    "value": "urn:uuid:77777777-7777-4777-8777-777777777777"
  },
  "timestamp": "2026-01-28T10:30:00+10:00",
  "entry": [
    {
      "fullUrl": "urn:uuid:11111111-1111-4111-8111-111111111111",
      "resource": {
        "resourceType": "Composition",
        "status": "final",
        "date": "2026-01-28T10:30:00+10:00",
        "title": "Discharge summary",
        "text": {
          "status": "generated",
          "div": "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Discharge summary.</p></div>"
        },
        "type": {
          "coding": [
            {
              "system": "http://loinc.org",
              "code": "18842-5",
              "display": "Discharge summary"
            }
          ]
        },
        "subject": {
          "reference": "urn:uuid:22222222-2222-4222-8222-222222222222"
        },
        "author": [
          {
            "reference": "urn:uuid:33333333-3333-4333-8333-333333333333"
          }
        ],
        "section": [
          {
            "text": {
              "status": "generated",
              "div": "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p>Heart rate, condition and procedure.</p></div>"
            },
            "entry": [
              {
                "reference": "urn:uuid:44444444-4444-4444-8444-444444444444"
              },
              {
                "reference": "urn:uuid:55555555-5555-4555-8555-555555555555"
              },
              {
                "reference": "urn:uuid:66666666-6666-4666-8666-666666666666"
              }
            ]
          }
        ]
      }
    },
    {
      "fullUrl": "urn:uuid:22222222-2222-4222-8222-222222222222",
      "resource": {
        "resourceType": "Patient",
        "identifier": [
          {
            "type": {
              "coding": [
                {
                  "system": "http://terminology.hl7.org/CodeSystem/v2-0203",
                  "code": "NI",
                  "display": "National unique individual identifier"
                }
              ]
            },
            "system": "http://ns.electronichealth.net.au/id/hi/ihi/1.0",
            "value": "8003608333647261"
          }
        ],
        "name": [
          {
            "family": "Smith",
            "given": ["John"]
          }
        ]
      }
    },
    {
      "fullUrl": "urn:uuid:33333333-3333-4333-8333-333333333333",
      "resource": {
        "resourceType": "Practitioner",
        "identifier": [
          {
            "system": "http://ns.electronichealth.net.au/id/hi/hpii/1.0",
            "value": "8003616566719020"
          }
        ],
        "name": [
          {
            "family": "Jones",
            "prefix": ["Dr"],
            "given": ["Sarah"]
          }
        ]
      }
    },
    {
      "fullUrl": "urn:uuid:44444444-4444-4444-8444-444444444444",
      "resource": {
        "resourceType": "Observation",
        "status": "final",
        "code": {
          "coding": [
            {
              "system": "http://loinc.org",
              "code": "8867-4",
              "display": "Heart rate"
            }
          ]
        },
        "subject": {
          "reference": "urn:uuid:22222222-2222-4222-8222-222222222222"
        },
        "valueQuantity": {
          "value": 72,
          "unit": "beats/min",
          "system": "http://unitsofmeasure.org",
          "code": "/min"
        }
      }
    },
    {
      "fullUrl": "urn:uuid:55555555-5555-4555-8555-555555555555",
      "resource": {
        "resourceType": "Condition",
        "clinicalStatus": {
          "coding": [
            {
              "system": "http://terminology.hl7.org/CodeSystem/condition-clinical",
              "code": "active"
            }
          ]
        },
        "code": {
          "coding": [
            {
              "system": "http://snomed.info/sct",
              "code": "233604007",
              "display": "Pneumonia"
            }
          ]
        },
        "subject": {
          "reference": "urn:uuid:22222222-2222-4222-8222-222222222222"
        }
      }
    },
    {
      "fullUrl": "urn:uuid:66666666-6666-4666-8666-666666666666",
      "resource": {
        "resourceType": "Procedure",
        "status": "completed",
        "code": {
          "coding": [
            {
              "system": "http://snomed.info/sct",
              "code": "80146002",
              "display": "Appendectomy"
            }
          ]
        },
        "subject": {
          "reference": "urn:uuid:22222222-2222-4222-8222-222222222222"
        },
        "performedDateTime": "2026-01-27T14:30:00+10:00"
      }
    }
  ]
}
```

#### Step 2: DocumentReference Created

The MHR system creates a DocumentReference instance that links to the stored Bundle, that includes these details:

- `DocumentReference.type` coding is copied from the `Composition.type` coding in the original Bundle (this would facilitate searching for specific document types)
- `DocumentReference.subject.identifier` is copied from the Patient resource in the original Bundle, specifically the IHI identifier (this would facilitate searching for documents by patient IHI)
- `DocumentReference.content.attachment.url` references the stored Bundle by its server assigned ID

```json
{
  "resourceType": "DocumentReference",
  "id": "docref-789012",
  "status": "current",
  "type": {
    "coding": [
      {
        "system": "http://loinc.org",
        "code": "18842-5",
        "display": "Discharge summary"
      }
    ]
  },
  "subject": {
    "reference": "Patient/123456",
    "identifier": {
      "type": {
        "coding": [
          {
            "system": "http://terminology.hl7.org/CodeSystem/v2-0203",
            "code": "NI",
            "display": "National unique individual identifier"
          }
        ]
      },
      "system": "http://ns.electronichealth.net.au/id/hi/ihi/1.0",
      "value": "8003608333647261"
    }
  },
  "author": [
    {
      "reference": "Practitioner/practitioner-901234"
    }
  ],
  "content": [
    {
      "attachment": {
        "contentType": "application/fhir+json",
        "url": "Bundle/bundle-123456"
      }
    }
  ]
}
```

#### Step 3: Extract and Store Individual Resources

Individual clinical resources are extracted from the Bundle and stored separately.

Internal ids within the original Bundle, used for internal referencing, are replaced with server-generated IDs and references within the resources are updated accordingly. Below are examples of extracted resources:

**Condition Resource:**

```json
{
  "resourceType": "Condition",
  "id": "condition-345678",
  "clinicalStatus": {
    "coding": [
      {
        "system": "http://terminology.hl7.org/CodeSystem/condition-clinical",
        "code": "active"
      }
    ]
  },
  "code": {
    "coding": [
      {
        "system": "http://snomed.info/sct",
        "code": "233604007",
        "display": "Pneumonia"
      }
    ]
  },
  "subject": {
    "reference": "Patient/123456"
  }
}
```

**Procedure Resource:**

```json
{
  "resourceType": "Procedure", 
  "id": "procedure-901234",
  "status": "completed",
  "code": {
    "coding": [
      {
        "system": "http://snomed.info/sct",
        "code": "80146002",
        "display": "Appendectomy"
      }
    ]
  },
  "subject": {
    "reference": "Patient/123456"
  },
  "performedDateTime": "2026-01-27T14:30:00+10:00"
}
```

**Observation Resource:**

```json
{
  "resourceType": "Observation",
  "id": "observation-567890",
  "status": "final",
  "code": {
    "coding": [
      {
        "system": "http://loinc.org",
        "code": "8867-4",
        "display": "Heart rate"
      }
    ]
  },
  "subject": {
    "reference": "Patient/123456"
  },
  "valueQuantity": {
    "value": 72,
    "unit": "beats/min"
  }
}
```

#### Step 4: Create Provenance Resource

A single Provenance resource is created linking the source document to all extracted resources:

```json
{
  "resourceType": "Provenance",
  "id": "provenance-112233",
  "target": [
    {
      "reference": "Condition/condition-345678"
    },
    {
      "reference": "Procedure/procedure-901234"
    },
    {
      "reference": "Observation/observation-567890"
    }
  ],
  "recorded": "2026-01-28T10:30:15+10:00",
  "activity": {
    "coding": [
      {
        "system": "http://terminology.hl7.org/CodeSystem/v3-DataOperation",
        "code": "CREATE"
      }
    ]
  },
  "agent": [
    {
      "type": {
        "coding": [
          {
            "system": "http://terminology.hl7.org/CodeSystem/provenance-participant-type",
            "code": "performer"
          }
        ]
      },
      "who": {
        "display": "MHR System"
      }
    }
  ],
  "entity": [
    {
      "role": "source",
      "what": {
        "reference": "DocumentReference/docref-789012"
      }
    }
  ]
}
```

#### Step 5: Response to Submitting Client

**Response:**

```HTTP
HTTP/1.1 201 Created
Content-Type: application/fhir+json
Location: Bundle/bundle-123456
```

**Response Body:**

```json
{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "information",
      "code": "informational",
      "details": {
        "text": "Bundle successfully stored and processed"
      }
    }
  ]
}
```
