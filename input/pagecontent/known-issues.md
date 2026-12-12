{% include table-styles.txt %}

This page consolidates decisions and details that remain subject to confirmation by the relevant MHR contract, terminology, or legal owners. The guide is a draft; these items are not settled requirements. Examples marked provisional or illustrative do not override normative requirements in the applicable profiles and CapabilityStatements.

<div class="mhr-styled-table" markdown="1">

| Area | Open decision or confirmation | Affected guidance |
|:-----|:-------------------------------|:------------------|
| Upload responses | Confirm HTTP status-code mappings and final failure behavior for validation, persistence, and superseding requests. | [First-class upload](mofFhirGateway_upload_firstclass.html) |
| Search behavior | Confirm whether MedicationDispense searches without a date bound return all matching resources or apply a default window; complete search-error behavior. | [MedicationDispense discovery](mofFhirGateway_discovery_firstclass_medicationdispense.html), [MedicationRequest discovery](mofFhirGateway_discovery_firstclass_medicationrequest.html) |
| Document retrieval | Confirm the business-identifier system for document Bundles, whether document discovery is paginated, and the supported read/retrieval pattern. | [Document discovery](mofFhirGateway_discovery_document.html), [Document retrieval](mofFhirGateway_retrieval_document.html) |
| Logical removal | Confirm the canonical document-business-state extension and final HTTP status mapping. | [Logical removal](mofFhirGateway_removal.html) |
| Terminology | Complete the external NCTS terminology references and confirm the applicable document-type terminology. | [Terminology](terminology.html), [Document discovery](mofFhirGateway_discovery_document.html) |
| OAuth | Confirm the token endpoint's requirement for digital_health_system. | [OAuth Developer Guide](OAuth-Developer-Guide.html) |
| Licensing | Confirm with the legal owner which MHR-authored and incorporated third-party materials are covered by each license notice. | [Licence and Legal](legal.html) |
| Standards | Confirm that the pinned AU Base and AU Core preview packages are the intended dependencies for publication and validation. | [Home page references](index.html), [SUSHI configuration](https://github.com/robstwd/MHR/blob/main/sushi-config.yaml) |
| Incomplete sections | Security/privacy and general implementation guidance remain under development. | [Security and Privacy](security-and-privacy.html), [Guidance](guidance.html) |

</div>