{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes discovery (listing) of MedicationDispense first-class resources for a patient, optionally constrained by a date range. For the shared discovery flow, authorisation, and NRS/document processing details, refer to [MHR FHIR API Gateway - Get first-class resources list](mofFhirGateway_discovery_firstclass.html).

### Prerequisites

- The client must have a valid IHI for the patient.
- The client must be authorised to access the MHR FHIR API Gateway.

### Get MedicationDispense List API Inputs

#### Search Parameters

The [MHR FHIR API Gateway - Get first-class resources list](mofFhirGateway_discovery_firstclass.html) page describes the common search parameters that can be used when retrieving first-class resources, including `patient.identifier`.

#### Resource Specific Search Parameters

In addition to the common search parameters, MedicationDispense list discovery supports the following resource-specific parameters:

##### Parameter: `whenhandedover`

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `whenhandedover`| The date the medication was handed over to the patient. Can only be used with the prefixes `gt`, `lt`, `ge`, or `le` (no other prefixes permitted). | [date](https://hl7.org/fhir/R4/search.html#date) | OPTIONAL |

</div>

Each value **SHALL** match the regular expression `^(gt\|lt\|ge\|le)?[0-9]{4}-[0-9]{2}-[0-9]{2}$`, i.e. an optional comparator prefix (`gt`, `lt`, `ge`, `le`) followed by a date in `YYYY-MM-DD` form.

The `whenhandedover` parameter **MAY** be repeated, up to a maximum of two occurrences, to bound a date range (a lower bound using `ge`/`gt` and an upper bound using `le`/`lt`).

### Pagination

MedicationDispense search supports `_count` and an opaque `_page_token`. `_count` accepts 1–100 and defaults to 20. The token is supplied by the response `Bundle.link` whose relation is `next`; clients **SHALL** follow that URL unchanged and must not construct or interpret the token.

Additional search parameters:

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `_page_token` | Opaque continuation token from the `next` link. | string | OPTIONAL |
| `_include` | Include the authorising prescription with `MedicationDispense:prescription`. | string | OPTIONAL |

</div>

### Examples

#### Example: All Available MedicationDispense Resources

The following below illustrates an example of a GET request to retrieve a list of all available MedicationDispense resources for a specific patient.

```HTTP
GET /MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361
```

> **TBD** What should happen if a date range is not provided? Return all matching resources, or default to the past 'n' months.

#### Example: MedicationDispense Resources Within a Date Range

The following below illustrates an example of a GET request to retrieve a list of MedicationDispense resources for the same patient, that were handed over between the date range of 1 January 2026 and 1 June 2026.

```HTTP
GET /MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &whenhandedover=ge2026-01-01
                        &whenhandedover=lt2026-06-01
```

#### Example: Get MedicationDispense List With Included Authorising Prescriptions

The client can also request the matching MedicationRequest resources that authorised each returned MedicationDispense, using the `_include=MedicationDispense:prescription` search parameter.

```HTTP
GET /MedicationDispense?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &whenhandedover=ge2026-01-01
                        &whenhandedover=lt2026-06-01
                        &_include=MedicationDispense:prescription
```

When this parameter is supplied, the matching MedicationDispense resources are returned with a `search.mode` of `match`, and any corresponding authorising MedicationRequest resources are returned with a `search.mode` of `include`. `Bundle.total` counts matching MedicationDispense resources only; included MedicationRequest entries do not contribute to the total. The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [
    {
      "fullUrl": "http://<baseUrl>/MedicationDispense/530852",
      "resource": {
        "resourceType": "MedicationDispense",
        "id": "530852",
        "authorizingPrescription": [
          {
            "reference": "MedicationRequest/451245"
          }
        ],
        <___ TRUNCATED FOR BREVITY ___>
      },
      "search": {
        "mode": "match"
      }
    },
    {
      "fullUrl": "http://<baseUrl>/MedicationRequest/451245",
      "resource": {
        "resourceType": "MedicationRequest",
        "id": "451245",
        <___ TRUNCATED FOR BREVITY ___>
      },
      "search": {
        "mode": "include"
      }
    }
  ]
}
```

### API response

#### Success - matching MedicationDispense resources found

When one or more MedicationDispense resources matching the specified patient identifier and date range are found, the API returns a Bundle of type `searchset` containing the matching resources. The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 2,
  "entry": [
    {
      "fullUrl": "http://<baseUrl>/MedicationDispense/530852",
      "resource": {
        "resourceType": "MedicationDispense",
        "id": "530852",
        "identifier": [
          {
            "system": "http://digitalhealth.gov.au/fhir/identifier",
            "value": "md-123"
          }
        ],
        <___ TRUNCATED FOR BREVITY ___>
      },
      "search": {
        "mode": "match"
      }
    },
    {
      "fullUrl": "http://<baseUrl>/MedicationDispense/530851",
      "resource": {
        "resourceType": "MedicationDispense",
        "id": "530851",
        "identifier": [
          {
            "system": "http://digitalhealth.gov.au/fhir/identifier",
            "value": "md-456"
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

#### Success - No MedicationDispense Resources Found

When no MedicationDispense resources match the specified patient identifier and date range, the API returns a Bundle of type `searchset` containing no matching resources. A response of `200 OK` is still returned as the search interaction was successfully executed.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 0
}
```

#### Failure

If an error is encountered during processing, an OperationOutcome response is returned to the caller. Details to come.
