### Usage notes

Use this identifier to refer to a specific business resource in MHR. For retrieval, use the identifier with the applicable resource-specific search interaction. Use the Information Set Identifier to group related resources, not to retrieve an individual resource.

To support MHR indexing and retrieval mechanisms, the identifier value **SHALL** be globally unique and conform to the dotted-decimal OID format. The profile enforces OID arc syntax, including the first-arc range (`0`–`2`) and the second-arc range (`0`–`39` when the first arc is `0` or `1`).

For example, `0.39.1`, `1.39.1`, and `2.25.123` are syntactically valid; `0.40.1`, `1.40.1`, `2.05.1`, and UUID strings are not. Any MHR-specific OID length limit remains to be confirmed.

Refer to the [MHR FHIR API Gateway - Get first-class resource](mofFhirGateway_retrieval_firstclass.html) page for further details on the usage of this identifier in MHR.
