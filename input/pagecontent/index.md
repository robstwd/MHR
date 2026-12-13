> {% include active-development-boilerplate.md %}

### Scope

**~~ Under development ~~**

This Implementation Guide (IG) defines the interaction between two actors: the MHR FHIR API Gateway Requester, an external client system that submits requests to access or contribute MHR content, and the MHR FHIR API Gateway Responder, which exposes the MHR FHIR API and processes those requests. It specifies the expected behaviours for each.

The capability statements in this IG set out the minimum operations and behaviours that conformant Requester and Responder implementations must support.

The MHR FHIR IG is an open specification, allowing implementers to extend it for their own use cases as long as they meet its conformance requirements. Feedback from the Australian FHIR Community Process (AFCP) strongly supported keeping the specification open, enabling a wider range of provider directory implementations and simplifying connectivity between systems.

### Introduction

**~~ Under development ~~**

MHR is Australia's secure consumer-controlled national electronic health record system that contains an online summary of an individual's key health information.

MHR enables consumers to securely access key health information online, anytime and anywhere, including in an emergency. It also allows healthcare providers to securely access and upload health information to support consumer's treatment and coordination of care.

### How to Read This Guide

This guide is divided into several pages which are listed at the top of each page in the menu bar.

- [Home](index.html): This page provides the introduction and scope for the implementation guide.
- [MHR Interfaces](mhr-interfaces.html): This page provides an overview of the My Health Record (MHR) interfaces.
  - [Upload Interfaces](mofFhirGateway_upload.html): This page provides details on the upload interfaces for the MHR FHIR services.
  - [Discovery Interfaces](mofFhirGateway_discovery.html): This page provides details on the discovery interfaces for the MHR FHIR services.
  - [Retrieval Interfaces](mofFhirGateway_retrieval.html): This page provides details on the retrieval interfaces for the MHR FHIR services.
  - [Logical Removal Interfaces](mofFhirGateway_removal.html): This page provides details on the logical removal interfaces for MHR content and clarifies that CRUD deletion is not part of the supported API surface.
- [Conformance](conformance.html): This page describes the set of rules to claim conformance to this guide including capability statements and actor definitions.
- [Guidance](guidance.html): This page provides implementation guidance and best practices for using the MHR FHIR IG.
- [Security and Privacy](security-and-privacy.html): This page provides security requirements including TLS encryption standards, FHIR communications security, and privacy obligations for MHR implementations.
- [FHIR Artefacts](artifacts.html): These pages provide detailed descriptions and formal definitions for all the FHIR artefacts defined in this guide.
  - [Artifacts Summary](artifacts.html): This page provides a comprehensive summary of all FHIR artifacts defined in this implementation guide including profiles, extensions, terminology, and other conformance resources.
  - [Actors](actors.html): This page defines the MHR actors.
  - [Capability Statements](capability-statements.html): This page defines the expected FHIR capabilities of MHR actors.
  - [Profiles and Extensions](profiles-and-extensions.html): This page lists the FHIR profiles and extensions that are defined in this guide.
  - [Search Parameters](search-parameters.html): This page lists the FHIR search parameters that are defined in this guide.
  - [Terminology](terminology.html): This page lists the FHIR terminology artefacts that are defined in this guide.
- [Examples](examples.html): This page lists the sample instances of FHIR resources conforming to the FHIR profiles defined in this guide.
- Support: This section provides support resources for implementers.
  - [Known Issues](known-issues.html): This page lists known issues with this specification at the time of publishing along with their descriptions.
  - [Downloads](downloads.html): This page provides links to downloadable artefacts including the FHIR NPM package.
- [Change Log](changelog.html): This page documents the version history and changes made to this implementation guide across different releases.
- [License and Legal](legal.html): This page lists the licensing, copyright, and disclaimers under which this guide is issued.

### Document Purpose and Scope

The primary aim of this implementation guide is to support implementers integrating with the MHR services using [FHIR, Release 4 (v{{ site.data.fhir.version }}) [HL7FHIR4]](#HL7FHIR4). It provides the technical specifications, FHIR profiles, and terminology definitions required for healthcare provider data exchange through MHR FHIR APIs.

This document describes specific system behaviours such as obligations, API HTTP response codes, and search parameters. Other system behavioural requirements such as the presentation of information and user experience are managed separately and must be met before systems can be assessed for conformance and granted access to MHR FHIR APIs.

Reference has been made to international and Australian Standards, and to Standards from HL7. The following standards are referred to in the text in such a way that some or all of its content constitutes requirements for the purposes of this specification:

* [FHIR, Release 4 (v{{ site.data.fhir.version }}) [HL7FHIR4]](#HL7FHIR4)
* [Australian Base Profiles Implementation Guide [HL7AUBIG]](#HL7AUBIG)
* [Australian Core Profiles Implementation Guide [HL7AUCIG]](#HL7AUCIG)
* [FHIRPath Specification v2.0.0 (Normative) [HL7FHIRPATH]](#HL7FHIRPATH)

Wherever possible, material in this specification is based on existing standards. All efforts have been made to minimise divergence from the HL7 Australia standards ([AU Core [HL7AUCIG]](#HL7AUCIG) and [AU Base [HL7AUBIG]](#HL7AUBIG)) to provide for system interoperability and compatibility with other profiles. Issues of an editorial nature in the source material (such as spelling or punctuation errors) are intentionally reproduced.

### Intended Audience

This implementation guide is aimed at software development teams, architects, designers and other technical personnel interested in implementing or consuming the My Health Record FHIR API services.

This implementation guide and related artefacts are technical in nature and the audience is expected to be familiar with the language of health data specifications and to have some familiarity with health information standards and specifications, such as FHIR.

### Relationships with Other Work

This implementation guide builds on other specifications, helping ensure a consistent approach to data sharing that should ease adoption. The specific guides used, and the portions relevant from each of them are as follows:

{% include dependency-table-short.xhtml %}

In addition to the AU Base and AU Core preview packages, this guide depends on `au.gov.digitalhealth.fhir.cc` at the floating version `current`. A fixed release and versioned web links for the preview dependencies remain to be confirmed.

### Cross Version Analysis

{% include cross-version-analysis.xhtml %}

### Global Profiles

{% include globals-table.xhtml %}

### References

|[<a name="HL7AUBIG">HL7AUBIG</a>]| HL7 Australia, AU Base Implementation Guide, preview package v7.0.0-preview1|
||Canonical URI: `http://hl7.org.au/fhir/ImplementationGuide/hl7.fhir.au.base`|

|[<a name="HL7FHIR4">HL7FHIR4</a>]|Health Level Seven, Inc., 30 October 2019, FHIR R4.|
||[http://hl7.org/fhir/R4/](http://hl7.org/fhir/R4/)|

|[<a name="HL7AUCIG">HL7AUCIG</a>]| HL7 Australia, AU Core Implementation Guide, preview package v3.0.0-preview1|
||Canonical URI: `http://hl7.org.au/fhir/core/ImplementationGuide/hl7.fhir.au.core`|

|[<a name="HL7FHIRPATH">HL7FHIRPATH</a>]| HL7 International, FHIRPath Specification, v2.0.0 Normative|
||[http://hl7.org/fhirpath/N1](http://hl7.org/fhirpath/N1)|
