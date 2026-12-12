// Invariants for MHR identifier

Invariant: const-1-identifier-value-oid
Description: "The identifier value SHALL be a valid Object Identifier (OID), expressed as a dotted-decimal numeric string (e.g. '2.25.12336700598455765556474351659180321001')."
Severity: #error
Expression: "matches('^((0|1)[.](0|[1-9]|[1-3][0-9])|2[.](0|[1-9][0-9]*))([.](0|[1-9][0-9]*))*$')"

// MHR Information Instance Identifier
// Reusable Identifier profile fixing the system used to uniquely identify a
// document instance persisted in MHR

Profile: MHR_Information_Instance_Identifier
Parent: Identifier
Id: mhr-informationinstanceidentifier
Title: "MHR Information Instance Identifier"
Description: "This identifier profile defines a unique business identifier for a single FHIR resource assigned by its creator. It is used to reference and retrieve the resource from MHR. A new identifier is assigned to each revision or representation of the resource. This identifier is distinct from the server-managed Resource.id."

* ^purpose = "The purpose of this profile is to define a unique identifier for each instance of a FHIR resource within the MHR, ensuring that each resource can be distinctly referenced and retrieved."

* ^status = #draft
* ^experimental = false
* . ^short = "MHR Information Instance Identifier"

// Commented out as of Nov 2026 as the below made-up type coding will need to be created in consultation with the AU FHIR community.
// * type.coding 1..1
// * type.coding = $v2-0203-au#III

* system 1..1
* system = $MHRInformationInstanceIdentifierSystem (exactly)

* value 1..1
* value ^short = "Globally unique Information Instance Identifier as an OID"
* value ^example[+].label = "ARC-based OID"
* value ^example[=].valueString = "1.2.36.1.2001.1005.52.20260112.1"
* value ^example[+].label = "UUID-converted OID"
* value ^example[=].valueString = "2.25.12336700598455765556474351659180321001"

* value obeys const-1-identifier-value-oid
