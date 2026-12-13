{% include table-styles.txt %}

#### Mapping of Practitioner to XCN datatype

The FHIR Practitioner elements are mapped to the HL7 V2 XCN (Extended Composite ID Number and Name for Persons) datatype as follows:

<div class="mhr-styled-table" markdown="1">

| Practitioner element | XCN component | Notes |
| --- | --- | --- |
| `Practitioner.name.family` | `XCN.2` (Family Name) | |
| `Practitioner.name.given[0]` | `XCN.3` (Given Name) | The first instance of the FHIR `Practitioner.name.given` array |
| `Practitioner.name.given[1..n]` | `XCN.4` (Second/Further Given Names) | The second and subsequent instances of the FHIR `Practitioner.name.given` array |
| `Practitioner.name.prefix` | `XCN.6` (Prefix) | |
| `Practitioner.identifier[hpii].value` | `XCN.1` (ID Number) | The HPI-I identifier value. The assigning authority is represented separately in `XCN.9`. |

</div>
