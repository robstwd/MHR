{% include table-styles.txt %}

### Usage notes

In the context of upload to the MHR as contained within a FHIR resource, Practitioner details herein **SHALL** match the submitted RESTful HTTP headers of the request for the author. Specifically:

<div class="mhr-styled-table" markdown="1">

| Header | Description | FHIR resource map |
|:----------|:------------|:------------|
| `MHR-Client-Username`| Username of the client user, as a string. For example "Dr. Frank Devine" | `Practitioner.name` |
| `MHR-Client-User-Id`| User ID of the client user, as a string. For example "8003618233389278" for an HPI-I | `Practitioner.identifier[hpii].value` when `MHR-Client-Id-Type` is `HPII` |
| `MHR-Client-Id-Type` | Type of client user identifier. | The mapping for `PortalUserIdentifier` and `LocalSystemIdentifier` is to be confirmed. |

</div>

The current profile requires an HPI-I in `Practitioner.identifier[hpii]`. How this requirement applies when the header uses a non-HPI-I identifier type is awaiting confirmation.

Refer to the [HTTP header requirements](header-requirements.html) page for details.

### Mapping to XCN

Refer to the [notes section below](StructureDefinition-mhr-practitioner-coexist.html#mapping-of-practitioner-to-xcn-datatype) for details on how the FHIR `Practitioner` elements map to the HL7 V2 XCN datatype.
