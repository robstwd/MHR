{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

### Overview

This page describes the common pattern for uploading first-class FHIR resources to the MHR FHIR API Gateway. It covers uploading new content as well as superseding existing content. Supersede is a variant of upload used when a new document or resource replaces an earlier version, and it follows the same authentication, payload, and validation model as upload

Resource-specific pages identify the supported resource type, the applicable profile, any resource-specific processing, and examples This upload pattern is applied to each supported resource type with a dedicated page describing any resource-specific examples. Supported resources include:

1. MedicationRequest - refer to [MHR FHIR API Gateway - Upload MedicationRequest](mofFhirGateway_upload_medicationrequest.html)
2. MedicationDispense - refer to [MHR FHIR API Gateway - Upload MedicationDispense](mofFhirGateway_upload_medicationdispense.html)

### Assumptions

The submitting client is assumed to have the necessary authentication and authorisation to perform the upload operation - refer to [OAuth Developer Guide for Organisation Access to MHR FHIR APIs](OAuth-Developer-Guide.html) for full details.

### Upload Process for Newly Submitted First-Class FHIR Resources

#### Sequence Diagram

In the following sequence diagram, the common upload interactions for first-class FHIR resources is illustrated, showing the flow from the FHIR Client to the MHR FHIR API Gateway, internal processing, and persistence in the MHR National Repository Service (NRS).

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal processing layer
  participant NRS as MHR NRS

  Client->>Gateway: POST /<<resource>>
  Gateway->>Processor: Send for processing
  Processor->>Processor: Validate submitted resource
  alt Validation succeeds
    Processor->>NRS: Forward resource for persistence
    NRS->>NRS: Persist resource
    NRS-->>Gateway: Persistence result
    Gateway-->>Client: Success response 201 back to client
  else Validation fails
    Gateway-->>Client: Error response with OperationOutcome
  end
```

##### Overview of steps

1. The FHIR Client sends a `POST` request to the MHR API Gateway for the resource type being uploaded, for example, `/MedicationRequest`.
2. The MHR API Gateway sends the resource for internal processing.
3. The internal processing layer instigates validation of the submitted resource against the profile applicable to that resource type.
4. When validation succeeds, the internal processing layer forwards the resource to the MHR NRS for persistence.
5. The MHR NRS persists the resource.
6. The MHR NRS returns the persistence result to the MHR API Gateway.
7. The MHR API Gateway returns a 201 Created response code and the persistence result to the client when the resource is successfully created.
8. The alternate path when validation fails, the MHR API Gateway returns an error response to the submitting client with an `OperationOutcome`.

### Inputs

The uploading client **SHALL** send a single FHIR resource instance in the request body and include the HTTP headers required by the interface.

The resource-specific upload pages identify the resource type, applicable profile, and any additional requirements for the request body.

#### HTTP Method

The uploading client **SHALL** use the `POST` HTTP method to submit the resource to the MHR API Gateway.

The endpoint for the upload operation corresponds to the resource type being submitted, following this pattern:

```
POST <external-base-url>/<resource type>
```

#### HTTP Headers

Refer to the [HTTP header requirements](header-requirements.html) page for details.

#### Request body

The body **SHALL** contain one resource of the resource type specified by the endpoint and **SHALL** conform to the profile identified on that resource type's upload page.

### Processing

The MHR FHIR API Gateway instigates a validation of the submitted resource including terminology requirements; this validation and the public response form part of the public API contract.

The MHR FHIR API Gateway's transaction Bundle, persistence process, and storage-provider response are internal implementation details.

### Outputs

To be confirmed:

On successful creation, the API Gateway **SHALL** return `201 Created` and a `Location` header for the created resource.

```HTTP
Location: https://<base>/<resourceType>/<id>/_history/<versionId>
```

On validation or persistence failure, the API Gateway **SHALL** return an appropriate HTTP error status and an `OperationOutcome`. The status-code mapping and failure behavior are to be confirmed. The response **SHALL** describe the issue without exposing internal diagnostics or sensitive information.

### Upload process for superseding an existing first-class FHIR resources

> **Draft proposal:** The following supersede workflow, examples, identifier rules and responses have not been confirmed by project architects or engineers and are not established gateway requirements.

The CapabilityStatements do not currently advertise conditional update. Whether an existing resource without an Information Set Identifier can be superseded, or requires a generated identifier, remains to be confirmed.

Under this proposal, a client would revise a previously uploaded first-class resource by **superseding** it rather than submitting a new, unrelated resource. Superseding would create a new version of the resource in the MHR NRS; the prior version would be retained as `_history` for audit purposes.

#### Sequence diagram

```mermaid
sequenceDiagram
  autonumber
  participant Client as FHIR Client
  participant Gateway as MHR API Gateway
  participant Processor as Internal processing layer
  participant NRS as MHR NRS

  Client->>Gateway: PUT /<<resource>>?identifier=<system>|<value>
  Gateway->>Processor: Send for processing
  Processor->>Processor: Resolve identifier to the existing resource being superseded
  alt Exactly one existing resource matches
    Processor->>Processor: Validate submitted resource
    alt Validation succeeds
      Processor->>NRS: Forward resource for persistence as a new version
      NRS->>NRS: Persist new version, retain prior version as history
      NRS-->>Gateway: Persistence result
      Gateway-->>Client: Success response 200 OK back to client
    else Validation fails
      Gateway-->>Client: Error response with OperationOutcome
    end
  else No match, or more than one resource matches
    Gateway-->>Client: Error response with OperationOutcome
  end
```

##### Overview of steps

1. The FHIR Client sends a `PUT` request to the MHR API Gateway for the resource type being superseded, addressed by the business identifier of the resource being replaced, for example, `/MedicationRequest?identifier=<system>|<value>`.
2. The MHR API Gateway sends the request for internal processing.
3. The internal processing layer resolves the identifier search to the single existing resource being superseded.
4. When exactly one resource matches, the internal processing layer instigates validation of the submitted resource against the profile applicable to that resource type, in the same way as for creation.
5. When validation succeeds, the internal processing layer forwards the resource to the MHR NRS for persistence as a new version.
6. The MHR NRS persists the new version and retains the prior version as `_history`.
7. The MHR NRS returns the persistence result to the MHR API Gateway.
8. The MHR API Gateway returns a 200 OK response code and the persistence result to the client when the resource is successfully superseded.
9. The alternate paths: when no resource matches the identifier, or more than one resource matches, or validation fails, the MHR API Gateway returns an error response to the submitting client with an `OperationOutcome`.

#### Inputs

The proposed request would send a single, complete FHIR resource instance representing the new revision in the request body, in the same way as for a create request, and include the HTTP headers required by the interface.

##### HTTP Method

The proposed interaction uses a conditional `PUT` to supersede an existing resource, addressing it by its current business identifier rather than its server-assigned id:

```
PUT <external-base-url>/<resource type>?identifier=<system>|<value>
```

`<value>` would be the identifier value currently held by the resource being superseded. Resource-specific upload pages identify the proposed business identifier for this purpose.

##### Request body identifiers

To establish the revision lineage, the proposal would require the submitted resource to:

- Include a new Information Instance Identifier value that is different from the one used to address the request and from every prior revision's Information Instance Identifier.
- Carry the same Information Set Identifier as the resource being superseded, unchanged across all revisions in the lineage.

Resource-specific upload pages identify the specific identifier slices this rule applies to and provide a worked example.

#### Processing

The MHR FHIR API Gateway would instigate the same validation of the submitted resource as for a create request, including terminology requirements.

In addition, the API Gateway would resolve the identifier search parameter to the resource being superseded. The following conflict conditions are provisional and to be confirmed, including their exact HTTP status codes:

- No existing resource matches the supplied identifier.
- More than one existing resource matches the supplied identifier.
- The submitted Information Instance Identifier has not actually changed from the resource being superseded.
- The submitted Information Set Identifier does not match the resource being superseded.

The MHR FHIR API Gateway's transaction Bundle, persistence process, and storage-provider response are internal implementation details.

#### Outputs

To be confirmed:

The proposed successful supersession response is `200 OK` with a `Location` header for the new version of the resource.

```HTTP
Location: https://<base>/<resourceType>/<id>/_history/<versionId>
```

On a conflict (no match, ambiguous match, or an identifier rule violation) or a validation failure, the proposal would return an appropriate HTTP error status and an `OperationOutcome`. The status-code mapping and failure behavior are to be confirmed. Error responses must not expose internal diagnostics or sensitive information.

### Example

#### Success

See the resource-specific upload page for a complete request and response example, covering both resource creation and supersession.

#### Failure

See the resource-specific upload page for representative validation, persistence, and supersession-conflict failure examples.
