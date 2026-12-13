Instance: mhr-fhir-gateway-responder-cs
InstanceOf: CapabilityStatement
Usage: #definition
Title: "MHR FHIR API Gateway Responder CapabilityStatement"
Description: """
API interactions exposed by the MHR FHIR API Gateway.
"""

* version = "26.0.0"
* date = "2026-10-23"
* name = "MHR_FHIR_API_Gateway_Responder"
* status = #draft
* description = "API interactions exposed by the MHR FHIR API Gateway."
* purpose = "The purpose of this CapabilityStatement is to define the API interactions exposed by the MHR FHIR API Gateway."
* kind = #capability
* software.name = "MHR FHIR API Gateway"
* fhirVersion = #4.0.1
// Only application/fhir+json is produced and accepted; other media types return HTTP 415
* format[0] = #json
* format[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* format[=].extension[0].valueCode = #SHALL

// Supporting Implementation Guides
* implementationGuide[0] = "http://hl7.org.au/fhir/ImplementationGuide/hl7.fhir.au.base"
* implementationGuide[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* implementationGuide[=].extension[0].valueCode = #SHALL
* implementationGuide[+] = "http://hl7.org.au/fhir/core/ImplementationGuide/hl7.fhir.au.core"
* implementationGuide[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* implementationGuide[=].extension[0].valueCode = #SHALL

* rest.mode = #server

* rest.documentation = """
API interactions exposed by the MHR FHIR API Gateway. 

Only `application/fhir+json` is produced and accepted; other media types return HTTP 415. 

For full details about HTTP header requirements refer to the [HTTP header requirements](header-requirements.html) page.

All errors are returned as an OperationOutcome.
"""

* rest.security.description = "Bearer token (JWT) authentication is required. Supply the token in the HTTP `Authorization` header as `Bearer` &lt;token&gt;."
* rest.security.service = http://terminology.hl7.org/CodeSystem/restful-security-service#OAuth "OAuth"
* rest.security.extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.security.extension[0].valueCode = #SHALL

// =======================================================================================================================================
// Patient resource operations
// =======================================================================================================================================

* rest.resource[0].type = #Patient
* rest.resource[=].documentation = "The patient endpoint exposes the `MHR_Remove_Document` custom operation used to logically hide a specific document from ordinary discovery and viewing for the nominated patient. This is a logical removal operation; it does not perform a standard CRUD delete."
* rest.resource[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].extension[0].valueCode = #SHALL
* rest.resource[=].operation[0].name = "MHR_Remove_Document"
* rest.resource[=].operation[=].definition = "http://digitalhealth.gov.au/fhir/mhr/OperationDefinition/mhr-remove-document"
* rest.resource[=].operation[=].documentation = "Logically remove a document from normal discovery and viewing for the specified patient, without performing a permanent CRUD delete. Requires a Parameters resource containing the patient IHI, document identifier, and removal reason."
* rest.resource[=].operation[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].operation[=].extension[0].valueCode = #SHALL

// =======================================================================================================================================
// MedicationRequest resource interactions
// =======================================================================================================================================

* rest.resource[+].type = #MedicationRequest

// only supports GET search interactions
* rest.resource[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-search-mode"
* rest.resource[=].extension[0].valueCode = #GET

// supported profiles
* rest.resource[=].supportedProfile[0] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-medicationrequest-coexist"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-medication-coexist"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-informationinstanceidentifier"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-informationsetidentifier"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].documentation = """
Only the search parameters listed in the following table are supported.

Medication resources **SHALL** be contained within the MedicationRequest resources and are not directly uploaded nor are searchable. However as contained resources they **SHALL** conform to the [MHR Medication Coexist](StructureDefinition-mhr-medication-coexist.html) profile.
"""

// Conditional create/update are not currently supported
* rest.resource[=].conditionalCreate = false
* rest.resource[=].conditionalUpdate = false

// Interactions - supported

* rest.resource[=].interaction[0].code = #search-type
* rest.resource[=].interaction[0].documentation = "Search for MedicationRequest resources."
* rest.resource[=].interaction[0].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].interaction[0].extension[0].valueCode = #SHALL

* rest.resource[=].interaction[+].code = #create
* rest.resource[=].interaction[=].documentation = "Create a new MedicationRequest resource."
* rest.resource[=].interaction[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].interaction[=].extension[0].valueCode = #SHALL

// Interactions - not supported

// * rest.resource[=].interaction[+].code = #read
// * rest.resource[=].interaction[=].documentation = "Direct read access to a MedicationRequest resource is not supported."
// * rest.resource[=].interaction[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].interaction[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].interaction[+].code = #vread
// * rest.resource[=].interaction[=].documentation = "`vread` access to a MedicationRequest resource is not supported."
// * rest.resource[=].interaction[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].interaction[=].modifierExtension[0].valueBoolean = true

// SearchParams - supported

* rest.resource[=].searchParam[0].name = "patient.identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Patient IHI in system|value form required for MedicationRequest retrieval. The system value **SHALL** be the IHI namespace `http://ns.electronichealth.net.au/id/hi/ihi/1.0`."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHALL

* rest.resource[=].searchParam[+].name = "identifier"
* rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/clinical-identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Business identifier of the MedicationRequest in system|value form required for MedicationRequest retrieval. The system value **SHALL** be the namespace for the Information Instance Identifier `http://ns.electronichealth.net.au/id/information-instance-identifier`."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHALL

* rest.resource[=].searchParam[+].name = "authoredon"
* rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/MedicationRequest-authoredon"
* rest.resource[=].searchParam[=].type = #date
* rest.resource[=].searchParam[=].documentation = "Proposed, pending gateway confirmation: optional MedicationRequest date search. Values must be valid Gregorian dates from `0001-01-01` to `9999-12-31` in `YYYY-MM-DD` day precision. A single value has no prefix (FHIR equality) or one of `gt`, `lt`, `ge`, `le`; explicit `eq` and other prefixes are not permitted. At most two occurrences are allowed: one `ge`/`gt` lower and one `le`/`lt` upper bound, in either order. The lower date must precede the upper date, or equal it only with `ge` and `le`. Duplicate bounds, unprefixed pairs, comma-separated values, invalid dates and conflicting ranges are rejected with HTTP 400 and an OperationOutcome. See the Get MedicationRequest list interface for details."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHOULD

* rest.resource[=].searchParam[+].name = "_count"
* rest.resource[=].searchParam[=].type = #number
* rest.resource[=].searchParam[=].documentation = "Optional requested page size (1-100, default 20); use with `_offset` to page through results."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #MAY

* rest.resource[=].searchParam[+].name = "_offset"
* rest.resource[=].searchParam[=].type = #number
* rest.resource[=].searchParam[=].documentation = "Optional zero-based index of the first result in a set of query results (default 0); use with `_count` for pagination."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #MAY

* rest.resource[=].extension[1].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].extension[1].valueCode = #SHALL
* rest.resource[=].extension[2].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-search-parameter-combination"
* rest.resource[=].extension[2].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].extension[2].extension[0].valueCode = #SHALL
* rest.resource[=].extension[2].extension[1].url = "required"
* rest.resource[=].extension[2].extension[1].valueString = "patient.identifier"
* rest.resource[=].extension[2].extension[2].url = "required"
* rest.resource[=].extension[2].extension[2].valueString = "identifier"

// SearchParams - not supported

// * rest.resource[=].searchParam[+].name = "category"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-category"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "code"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-code"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "date"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-date"
// * rest.resource[=].searchParam[=].type = #date
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "encounter"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-encounter"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "intended-dispenser"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-intended-dispenser"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "intended-performer"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-intended-performer"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "intended-performertype"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-intended-performertype"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "intent"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-intent"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "medication"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-medication"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "priority"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-priority"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "requester"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-requester"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "status"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-status"
// * rest.resource[=].searchParam[=].type = #token
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// * rest.resource[=].searchParam[+].name = "subject"
// * rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/medicationrequest-subject"
// * rest.resource[=].searchParam[=].type = #reference
// * rest.resource[=].searchParam[=].documentation = "This search parameter is not supported by the MHR FHIR API Gateway"
// * rest.resource[=].searchParam[=].modifierExtension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-prohibited"
// * rest.resource[=].searchParam[=].modifierExtension[0].valueBoolean = true

// =======================================================================================================================================

// =======================================================================================================================================
// MedicationDispense resource interactions
// =======================================================================================================================================

* rest.resource[+].type = #MedicationDispense

// only supports GET search interactions
* rest.resource[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-search-mode"
* rest.resource[=].extension[0].valueCode = #GET

// supported profiles
* rest.resource[=].supportedProfile[0] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-medicationdispense-coexist"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-medication-coexist"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-informationinstanceidentifier"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].supportedProfile[+] = "http://digitalhealth.gov.au/fhir/mhr/StructureDefinition/mhr-informationsetidentifier"
* rest.resource[=].supportedProfile[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].supportedProfile[=].extension[0].valueCode = #SHALL

* rest.resource[=].documentation = """
Only the search parameters listed in the following table are supported.

Medication resources **SHALL** be contained within the MedicationDispense resources and are not directly uploaded nor are searchable. However as contained resources they **SHALL** conform to the [MHR Medication Coexist](StructureDefinition-mhr-medication-coexist.html) profile.
"""

// Conditional create/update are not currently supported
* rest.resource[=].conditionalCreate = false
* rest.resource[=].conditionalUpdate = false

// Interactions - supported

* rest.resource[=].interaction[0].code = #search-type
* rest.resource[=].interaction[0].documentation = "Search for MedicationDispense resources."
* rest.resource[=].interaction[0].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].interaction[0].extension[0].valueCode = #SHALL

* rest.resource[=].interaction[+].code = #create
* rest.resource[=].interaction[=].documentation = "Create a new MedicationDispense resource."
* rest.resource[=].interaction[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].interaction[=].extension[0].valueCode = #SHALL

// SearchParams - supported

* rest.resource[=].searchParam[0].name = "patient.identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Patient IHI in system|value form required for MedicationDispense retrieval. The system value must be the IHI namespace `http://ns.electronichealth.net.au/id/hi/ihi/1.0`."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHALL

* rest.resource[=].searchParam[+].name = "identifier"
* rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/clinical-identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Business identifier of the MedicationDispense in system|value form required for retrieval. The system value **SHALL** be the namespace for the Information Instance Identifier `http://ns.electronichealth.net.au/id/information-instance-identifier`."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHALL

* rest.resource[=].searchParam[+].name = "whenhandedover"
* rest.resource[=].searchParam[=].definition = "http://hl7.org/fhir/SearchParameter/MedicationDispense-whenhandedover"
* rest.resource[=].searchParam[=].type = #date
* rest.resource[=].searchParam[=].documentation = "Proposed, pending gateway confirmation: optional MedicationDispense date search. Values must be valid Gregorian dates from `0001-01-01` to `9999-12-31` in `YYYY-MM-DD` day precision. A single value has no prefix (FHIR equality) or one of `gt`, `lt`, `ge`, `le`; explicit `eq` and other prefixes are not permitted. At most two occurrences are allowed: one `ge`/`gt` lower and one `le`/`lt` upper bound, in either order. The lower date must precede the upper date, or equal it only with `ge` and `le`. Duplicate bounds, unprefixed pairs, comma-separated values, invalid dates and conflicting ranges are rejected with HTTP 400 and an OperationOutcome. See the Get MedicationDispense list interface for details."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #SHOULD

* rest.resource[=].searchParam[+].name = "_count"
* rest.resource[=].searchParam[=].type = #number
* rest.resource[=].searchParam[=].documentation = "Optional requested page size (1-100, default 20)."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #MAY

* rest.resource[=].searchParam[+].name = "_page_token"
* rest.resource[=].searchParam[=].type = #string
* rest.resource[=].searchParam[=].documentation = "Optional opaque paging cursor taken from a Bundle.link `next` URL."
* rest.resource[=].searchParam[=].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].searchParam[=].extension[0].valueCode = #MAY

* rest.resource[=].extension[1].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].extension[1].valueCode = #SHALL
* rest.resource[=].extension[2].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-search-parameter-combination"
* rest.resource[=].extension[2].extension[0].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-expectation"
* rest.resource[=].extension[2].extension[0].valueCode = #SHALL
* rest.resource[=].extension[2].extension[1].url = "required"
* rest.resource[=].extension[2].extension[1].valueString = "patient.identifier"
* rest.resource[=].extension[2].extension[2].url = "required"
* rest.resource[=].extension[2].extension[2].valueString = "identifier"

// SearchParams - not supported
