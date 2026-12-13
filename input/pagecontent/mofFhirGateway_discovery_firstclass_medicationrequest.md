{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes discovery (listing) of MedicationRequest first-class resources for a patient, optionally constrained by a date range. For the shared discovery flow, authorisation, and NRS/document processing details, refer to [MHR FHIR API Gateway - Get first-class resources list](mofFhirGateway_discovery_firstclass.html).

### Prerequisites

- The client must have a valid IHI for the patient.
- The client must be authorised to access the MHR FHIR API Gateway.

### Get MedicationRequest List API Inputs

#### Search Parameters

The [MHR FHIR API Gateway - Get first-class resources list](mofFhirGateway_discovery_firstclass.html) page describes the common search parameters that can be used when retrieving first-class resources, including `patient.identifier`.

#### Resource Specific Search Parameters

In addition to the common search parameters, MedicationRequest retrieval supports the following resource-specific parameter:

##### Parameter: `authoredon`

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `authoredon` | One or two date bounds for list retrieval. | [date](https://hl7.org/fhir/R4/search.html#date) | OPTIONAL |

</div>

> **Draft proposal:** The input limits and error handling below require confirmation against the gateway contract; they are not yet established gateway behaviour.

Each value would match the regular expression `^(gt|lt|ge|le)?[0-9]{4}-[0-9]{2}-[0-9]{2}$` (using regex alternation). This checks the shape only: the date would also be a valid Gregorian calendar date from `0001-01-01` to `9999-12-31`. Only day precision (`YYYY-MM-DD`) is accepted, not a year, month, or date-time. The only permitted prefixes are `gt`, `lt`, `ge`, and `le`; an absent prefix means FHIR `eq` (equality at day precision), while an explicit `eq` is not accepted.

The `authoredon` parameter may occur once or twice; comma-separated values are not permitted. A single value may use any permitted prefix or no prefix. Two occurrences would consist of one lower bound (`ge` or `gt`) and one upper bound (`le` or `lt`), in either order; unprefixed values and duplicate lower or upper bounds are not permitted in a pair. The lower date would be earlier than the upper date, or equal only when the prefixes are `ge` and `le`. Prefixes have their [FHIR date search](https://hl7.org/fhir/R4/search.html#date) meanings.

The responder would reject malformed or invalid dates, unsupported prefixes, more than two occurrences, and invalid or conflicting bounds with HTTP `400 Bad Request` and an `OperationOutcome`. A valid range that finds no matching resources returns an empty searchset.

For point values, consecutive-day bounds such as `gt2026-01-01` and `lt2026-01-02` define an empty interval even though the lower date precedes the upper date. Whether the gateway rejects such a range or returns an empty searchset, the timezone for date-only bounds against stored timestamps, acceptance of explicit `eq`, the backend date limits, and the error status all remain to be confirmed.

For example, `authoredon=2024-02-29` and `authoredon=le2026-01-01&authoredon=ge2026-01-01` are valid. `authoredon=2023-02-29`, `authoredon=eq2026-01-01`, `authoredon=ge2026-01-01&authoredon=gt2026-02-01`, and `authoredon=gt2026-01-01&authoredon=le2026-01-01` are invalid.

### Examples

#### Example: All Available MedicationRequest Resources

The following below illustrates an example of a GET request to retrieve a list of all available MedicationRequest resources for a specific patient.

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
```

#### Example: MedicationRequest Resources Within a Date Range

An example usage bounding the authored date between 1 January 2026 and 1 June 2026 is:

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &authoredon=ge2026-01-01
                        &authoredon=lt2026-06-01
```

An example usage retrieving MedicationRequest resources authored on or after 1 January 2026 (lower bound only) is:

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &authoredon=ge2026-01-01
```

An example usage retrieving MedicationRequest resources authored before 1 June 2026 (upper bound only) is:

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &authoredon=lt2026-06-01
```

### API Response

#### Success - Matching MedicationRequest Resources Found

When one or more MedicationRequest resources matching the specified patient identifier and date range are found, the API returns a Bundle of type `searchset` containing the matching resource(s). The following is a potential response with most of the content removed to focus on the Bundle searchset response.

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
      "fullUrl": "http://<baseUrl>/MedicationRequest/447784",
      "resource": {
        "resourceType": "MedicationRequest",
        "id": "447784",
        "identifier": [
          {
            "system": "http://ns.electronichealth.net.au/id/information-instance-identifier",
            "value": "2.25.654167167191398137697"
          },
          {
            "system": "http://ns.electronichealth.net.au/id/information-set-identifier",
            "value": "2.25.654167167191398137698"
          }
        ],
        <___ TRUNCATED FOR BREVITY ___>
      },
      "search": {
        "mode": "match"
      }
    },
    {
      "fullUrl": "http://<baseUrl>/MedicationRequest/447789",
      "resource": {
        "resourceType": "MedicationRequest",
        "id": "447789",
        "identifier": [
          {
            "system": "http://ns.electronichealth.net.au/id/information-instance-identifier",
            "value": "2.25.12336700598455765556474351659180321001"
          },
          {
            "system": "http://ns.electronichealth.net.au/id/information-set-identifier",
            "value": "2.25.12336700598455765556474351659180321002"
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

#### Success - No MedicationRequest Resources Found

When no MedicationRequest resources match the specified patient identifier and date range, the API returns a Bundle of type `searchset` containing no matching resources. A response of `200 OK` is still returned as the search interaction was successfully executed.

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
