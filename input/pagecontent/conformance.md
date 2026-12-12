**~~ Under development ~~**

This page records the conformance expectations for the following two actors:

- [MHR FHIR API Gateway Requester](CapabilityStatement-mhr-fhir-gateway-requester-cs.html)
- [MHR FHIR API Gateway Responder](CapabilityStatement-mhr-fhir-gateway-responder-cs.html)

### FHIR Conformance

Conformance requirements are centred on client systems' ability to parse, validate, and consume FHIR resources that conform to the MHR profile specifications. Implementations **SHALL** demonstrate profile conformance by respecting the data structures defined in profiles and adhering to the structural definitions, cardinality constraints, invariants, and terminology bindings specified within the MHR profiles when processing resources retrieved from the MHR FHIR API Gateway.

#### Profiles and Data Structure Conformance

Client systems claiming conformance as a **MHR FHIR API Gateway Requester** **SHALL** be able to correctly interpret and process resources conforming to the following target profiles, respecting their defined data structures:

- [MHR MedicationDispense Coexist](StructureDefinition-mhr-medicationdispense-coexist.html) — medication dispense data structure conformance for upload, discovery and reads
- [MHR MedicationRequest Coexist](StructureDefinition-mhr-medicationrequest-coexist.html) — medication request data structure conformance for discovery and reads
- [MHR Medication Coexist](StructureDefinition-mhr-medication-coexist.html) — medication data structure conformance for discovery and reads

For the profiles above, MHR FHIR API Gateway Requesters **SHALL** support the interactions marked required in the target `CapabilityStatement`. For MedicationRequest and MedicationDispense, the published statements require `create` for upload and `search-type` for discovery and identifier-based retrieval; they do not declare a direct `read` interaction. Requesters **SHALL** correctly parse and use resources according to the applicable profiles. See the FHIR HTTP operations documentation ([FHIR HTTP operations](https://hl7.org/fhir/R4/http.html)) and the AU Core general requirements ([AU Core general requirements](https://hl7.org.au/fhir/core/2.0.0-ballot/general-requirements.html)) for full details.

#### Search Parameters and Terminology

Where a SearchParameter is of type token, the MHR FHIR API Gateway Requester Actor **SHOULD** supply `system|code` or `system|value` using the code systems and value sets referenced by the IG. If a system is not available, then a value alone may be supplied. However, implementers must have in place mechanisms that clearly identify or mark matching values belonging to different systems. The published IG and the target server's `CapabilityStatement` should be consulted for the authoritative list of recommended SearchParameters and the expected token ValueSets. Although some value sets may be `preferred` rather than `required`, Requesters are strongly recommended to adopt those value sets where appropriate to maximise interoperability and minimise integration effort.

#### Error Handling

MHR FHIR API Gateway Requesters **SHALL** correctly handle OperationOutcome responses and non-2xx HTTP responses returned by servers.

#### Conformance Testing

Conformance tests **SHOULD** verify that Requester implementations can:

- Perform `create` and `search-type` interactions against MedicationDispense and MedicationRequest as declared in the CapabilityStatement, including identifier-based retrieval through search (Medication resources are contained within these resources)
- Handle multiple-result searches and pagination
- Respect server-declared search parameters and handle unsupported parameters gracefully
- Properly process OperationOutcome responses and error conditions

This document is intentionally narrow in scope for the Requester actor.

#### Missing Data

It is an expectation that [MHR FHIR API Gateway Requester Actor](CapabilityStatement-mhr-fhir-gateway-requester-cs.html) implementers **SHALL** be able to handle cases where data is absent. The [`DataAbsentReason`](https://hl7.org/fhir/R4/extension-data-absent-reason.html) extension may be used only where the element and applicable profile permit it. Adding this extension does not by itself satisfy a required element's cardinality or make an otherwise non-conformant resource conformant.


### Software Conformance Profile

A risk-based MHR FHIR API Gateway conformance profile will be developed for connecting systems to mitigate the identified risks and describe desired software behaviours. The software developer must ensure their system behaves in accordance with the desired behaviours outlined in the conformance profile and associated artefacts.

#### Software Conformance Assessment

The conformance assessment approach and the associated test specification will be developed for connecting systems. The software developer must demonstrate conformance to the relevant Conformance Profile in addition to meeting the FHIR conformance requirements in section above for the MHR FHIR API Gateway.
