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

In addition to the common search parameters, MedicationDispense retrieval supports the following resource-specific parameter:

##### Parameter: `whenhandedover`

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `whenhandedover`| The date the medication was handed over to the patient, optionally constrained by date bounds. | [date](https://hl7.org/fhir/R4/search.html#date) | OPTIONAL |

</div>

> **Draft proposal:** The input limits and error handling below require confirmation against the gateway contract; they are not yet established gateway behaviour.

Each value would match the regular expression `^(gt|lt|ge|le)?[0-9]{4}-[0-9]{2}-[0-9]{2}$` (using regex alternation). This checks the shape only: the date would also be a valid Gregorian calendar date from `0001-01-01` to `9999-12-31`. Only day precision (`YYYY-MM-DD`) is accepted, not a year, month, or date-time. The only permitted prefixes are `gt`, `lt`, `ge`, and `le`; an absent prefix means FHIR `eq` (equality at day precision), while an explicit `eq` is not accepted.

The `whenhandedover` parameter may occur once or twice; comma-separated values are not permitted. A single value may use any permitted prefix or no prefix. Two occurrences would consist of one lower bound (`ge` or `gt`) and one upper bound (`le` or `lt`), in either order; unprefixed values and duplicate lower or upper bounds are not permitted in a pair. The lower date would be earlier than the upper date, or equal only when the prefixes are `ge` and `le`. Prefixes have their [FHIR date search](https://hl7.org/fhir/R4/search.html#date) meanings.

The responder would reject malformed or invalid dates, unsupported prefixes, more than two occurrences, and invalid or conflicting bounds with HTTP `400 Bad Request` and an `OperationOutcome`. A valid range that finds no matching resources returns an empty searchset.

For point values, consecutive-day bounds such as `gt2026-01-01` and `lt2026-01-02` define an empty interval even though the lower date precedes the upper date. Whether the gateway rejects such a range or returns an empty searchset, the timezone for date-only bounds against stored timestamps, acceptance of explicit `eq`, the backend date limits, and the error status all remain to be confirmed.

For example, `whenhandedover=2024-02-29` and `whenhandedover=le2026-01-01&whenhandedover=ge2026-01-01` are valid. `whenhandedover=2023-02-29`, `whenhandedover=eq2026-01-01`, `whenhandedover=ge2026-01-01&whenhandedover=gt2026-02-01`, and `whenhandedover=gt2026-01-01&whenhandedover=le2026-01-01` are invalid.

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

When this parameter is supplied, the matching MedicationDispense resources are returned with a `search.mode` of `match`, and any corresponding authorising MedicationRequest resources are returned with a `search.mode` of `include`. The following is a potential response with most of the content removed to focus on the Bundle searchset response.

```HTTP
200 OK
```

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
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

The proposed date-validation response is `400 Bad Request` with an `OperationOutcome`, pending gateway confirmation as described above. Other failure status mappings remain to be confirmed.
