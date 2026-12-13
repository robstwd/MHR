**~~ Under development ~~**

This page describes requester conformance and references the corresponding responder capabilities:

- [MHR FHIR API Gateway Requester](ActorDefinition-mhr-fhir-gateway-requester.html)
- [MHR FHIR API Gateway Responder](ActorDefinition-mhr-fhir-gateway-responder.html)

### FHIR Conformance

Conformance requirements are centred on client systems' ability to parse, validate, and consume FHIR resources that conform to the MHR profile specifications. Implementations **SHALL** demonstrate profile conformance by respecting the data structures defined in profiles and adhering to the structural definitions, cardinality constraints, invariants, and terminology bindings specified within the MHR profiles when processing resources retrieved from the MHR FHIR API Gateway.

#### Profiles and Data Structure Conformance

Client systems claiming conformance as a **MHR FHIR API Gateway Requester** **SHALL** be able to correctly interpret and process resources conforming to the following target profiles, respecting their defined data structures:

- [MHR MedicationDispense Coexist](StructureDefinition-mhr-medicationdispense-coexist.html) — medication dispense data structure conformance for upload, discovery and retrieval
- [MHR MedicationRequest Coexist](StructureDefinition-mhr-medicationrequest-coexist.html) — medication request data structure conformance for upload, discovery and retrieval
- [MHR Medication Coexist](StructureDefinition-mhr-medication-coexist.html) — contained medication data structure conformance

For the profiles above, MHR FHIR API Gateway Requesters **SHALL** support the interactions marked required in the target `CapabilityStatement`. For MedicationRequest and MedicationDispense, the published statements require `create` for upload and `search-type` for discovery and identifier-based retrieval; they do not declare a direct `read` interaction. They also require the `Patient/$remove-document` operation for logical document removal. Requesters **SHALL** correctly parse and use resources according to the applicable profiles. See [FHIR HTTP operations](https://hl7.org/fhir/R4/http.html) and the general requirements in the AU Core dependency listed on the [home page](index.html#relationships-with-other-work).

#### Search Parameters and Terminology

Where a SearchParameter is of type token, the MHR FHIR API Gateway Requester Actor **SHOULD** supply `system|code` or `system|value` using the code systems and value sets referenced by the IG. The `patient.identifier` and information instance `identifier` searches require the documented `system|value` form. Consult the interface and target server's `CapabilityStatement` for other parameters and their permitted forms.

#### Error Handling

MHR FHIR API Gateway Requesters **SHALL** correctly handle OperationOutcome responses and non-2xx HTTP responses returned by servers.

#### Conformance Testing

Conformance tests **SHOULD** verify that Requester implementations can:

- Perform `create` and `search-type` interactions against MedicationDispense and MedicationRequest as declared in the CapabilityStatement, including identifier-based retrieval through search (Medication resources are contained within these resources)
- Invoke `Patient/$remove-document` as declared in the CapabilityStatement
- Handle multiple-result searches and pagination
- Respect server-declared search parameters and handle unsupported parameters gracefully
- Properly process OperationOutcome responses and error conditions

This document is intentionally narrow in scope for the Requester actor.

#### Missing Data

It is an expectation that [MHR FHIR API Gateway Requester Actor](ActorDefinition-mhr-fhir-gateway-requester.html) implementers **SHALL** be able to handle cases where data is absent. The [`DataAbsentReason`](https://hl7.org/fhir/R4/extension-data-absent-reason.html) extension may represent an absent primitive value in a structurally present element where permitted, but cannot override profile constraints or business rules requiring a value, such as a fixed identifier system or a required IHI. Consult the missing-data guidance in the AU Core dependency and the applicable MHR profile.


### Software Conformance Profile

A risk-based MHR FHIR API Gateway conformance profile will be developed for connecting systems to mitigate the identified risks and describe desired software behaviours. The software developer must ensure their system behaves in accordance with the desired behaviours outlined in the conformance profile and associated artefacts.

#### Software Conformance Assessment

The conformance assessment approach and the associated test specification will be developed for connecting systems. The software developer must demonstrate conformance to the relevant Conformance Profile in addition to meeting the FHIR conformance requirements in section above for the MHR FHIR API Gateway.
