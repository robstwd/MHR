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

In addition to the common search parameters, MedicationRequest list discovery supports the following resource-specific parameters:

##### Parameter: `authoredon`

<div class="mhr-styled-table" markdown="1">

| Parameter | Description | Type | Conformance |
|:----------|:------------|:------------|:------------|
| `authoredon` | One or two date bounds for list retrieval. | [date](https://hl7.org/fhir/R4/search.html#date) | OPTIONAL |
| `_offset` | Zero-based offset for list discovery. | number | OPTIONAL |

</div>

Each value **SHALL** match the regular expression `^(gt\|lt\|ge\|le)?[0-9]{4}-[0-9]{2}-[0-9]{2}$`, i.e. an optional comparator prefix (`gt`, `lt`, `ge`, `le`) followed by a date in `YYYY-MM-DD` form.

The `authoredon` parameter **MAY** be repeated, up to a maximum of two occurrences, to bound a date range (a lower bound using `ge`/`gt` and an upper bound using `le`/`lt`).

### Pagination

MedicationRequest search supports `_count` and the zero-based `_offset` continuation parameter. `_count` accepts 1–100 and defaults to 20; `_offset` defaults to 0. To continue, clients **SHALL** follow the URL in the response `Bundle.link` whose relation is `next`, rather than calculating an offset from the number of entries.

For example, a response containing one match on the first of two pages might contain:

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 2,
  "link": [
    { "relation": "self", "url": "https://example.org/fhir/MedicationRequest?patient.identifier=http%3A%2F%2Fns.electronichealth.net.au%2Fid%2Fhi%2Fihi%2F1.0%7C8003608833357361&_count=1" },
    { "relation": "next", "url": "https://example.org/fhir/MedicationRequest?patient.identifier=http%3A%2F%2Fns.electronichealth.net.au%2Fid%2Fhi%2Fihi%2F1.0%7C8003608833357361&_count=1&_offset=1" }
  ],
  "entry": [
    { "resource": { "resourceType": "MedicationRequest", "id": "447784" }, "search": { "mode": "match" } }
  ]
}
```

The entry is abbreviated to illustrate pagination rather than a complete conformant resource.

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
                        &identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081
                        &authoredon=ge2026-01-01
                        &authoredon=lt2026-06-01
```

An example usage retrieving MedicationRequest resources authored on or after 1 January 2026 (lower bound only) is:

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081
                        &authoredon=ge2026-01-01
```

An example usage retrieving MedicationRequest resources authored before 1 June 2026 (upper bound only) is:

```HTTP
GET /MedicationRequest?patient.identifier=http://ns.electronichealth.net.au/id/hi/ihi/1.0|8003608833357361 
                        &identifier=http://ns.electronichealth.net.au/id/information-instance-identifier|2.25.211093360279117420001397522837800873081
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

If an error is encountered during processing, an OperationOutcome response is returned to the caller. Details to come.
