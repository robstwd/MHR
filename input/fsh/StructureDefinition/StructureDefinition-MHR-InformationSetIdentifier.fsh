// MHR Information Set Identifier
// Reusable Identifier profile fixing the system used to identify the lineage
// (set of revisions) a document instance belongs to.

Profile: MHR_Information_Set_Identifier
Parent: Identifier
Id: mhr-informationsetidentifier
Title: "MHR Information Set Identifier"
Description: "This identifier profile defines a unique business identifier for a set of related FHIR resources. It remains common across the same logical set or revision lineage, such as different representations or versions of the same clinical information." 

* ^purpose = "The purpose of this profile is to define a unique identifier for each set of related FHIR resources within the MHR, ensuring that all resources belonging to the same logical set or revision lineage can be distinctly referenced and retrieved."
* ^status = #draft
* ^experimental = false
* . ^short = "MHR Information Set Identifier"

// Commented out as of Nov 2026 as the below made-up type coding will need to be created in consultation with the AU FHIR community.
// * type.coding 1..1
// * type.coding = $v2-0203-au#ISI

* system 1..1
* system = $MHRInformationSetIdentifierSystem (exactly)

* value 1..1
* value ^short = "Globally unique Information Set Identifier as an OID"
* value ^example[+].label = "ARC-based OID"
* value ^example[=].valueString = "1.2.36.1.2001.1005.52.20260112.1"
* value ^example[+].label = "UUID-converted OID"
* value ^example[=].valueString = "2.25.12336700598455765556474351659180321001"

* value obeys const-1-identifier-value-oid
