{% include table-styles.txt %}

{% include status-progress.md status="wip" %}

The following tables outline the MHR API Gateway server requirements with regards to HTTP headers

### Request

<div class="mhr-styled-table" markdown="1">

| Header                | Conformance | Value(s)                                                               | Notes                                                                                                                                                                                           |
| --------------------- | ----------- | ---------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `Authorization`       | Required    | `Bearer <access-token>`                                                | OAuth 2.0 bearer token used for authentication and authorization. JWT access token issued by MoF IDAM. For full details, refer to the [OAuth Developer Guide](OAuth-Developer-Guide.html) page. |
| `Content-Type`        | Required    | `application/fhir+json`                                                | Only for `POST` and `PUT` requests. Request body media type. Only `application/fhir+json` is accepted.                                                                                          |
| `MHR-Client-User-Id`  | Required    | E.g. `8003618233389278`                                                      | User identifier of the client. The example is an HPI-I. |
| `MHR-Client-Id-Type`  | Required    | `HPII`, `PortalUserIdentifier`, or `LocalSystemIdentifier`             | Type of the individual user identifier in `MHR-Client-User-Id`. `HPIO` identifies an organisation and is not an allowed value here; organisation context is supplied in the OAuth token request's `accessing_org_id`. |
| `MHR-Client-Username` | Required    | E.g. `Dr. Frank Devine`                                                  | Username of the client user.                                                                                                                                                    |
| `Accept`              | Optional    | `application/fhir+json`                                                | Defaults to `application/fhir+json` when absent.                                                                                                                                                |
| `X-Request-Id`        | Optional    | 1 to 36 characters, for example `d35f3b53-a31f-0e66-9ee4-2a91ec832ff9` | Client-generated correlation id, returned in the `X-Request-Id` response header. A longer value is rejected.                                                                                    |

</div>

Other headers submitted by the client may be overwritten by the API Gateway or ignored by the server.

The expected formats and case sensitivity of `PortalUserIdentifier` and `LocalSystemIdentifier` values remain to be confirmed.

#### Example

An illustrative example:

```HTTP
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
Content-Type: application/fhir+json
Accept: application/fhir+json
X-Request-Id: c2f1a7e4-5b0d-4f3e-8a6b-9d2e7c1f0a34
MHR-Client-User-Id: 8003618233389278
MHR-Client-Id-Type: HPII
MHR-Client-Username: Dr. Frank Devine
```

### Response

<div class="mhr-styled-table" markdown="1">

| Header         | Applies to            | Value(s)                                 | Notes                                                     |
| -------------- | --------------------- | ---------------------------------------- | --------------------------------------------------------- |
| `Content-Type` | All responses         | `application/fhir+json`                  |                                                           |
| `X-Request-Id` | All responses         | The client-supplied `X-Request-Id` value |                                                           |
| `Retry-After`  | `429` error responses | Integer number of seconds (minimum 0)    | The number of seconds to wait before retrying the request |

</div>

Other additional response headers will be propagated to the client as received from the server.

#### Example

An illustrative example:

```HTTP
HTTP/1.1 200 OK
Content-Type: application/fhir+json
X-Request-Id: c2f1a7e4-5b0d-4f3e-8a6b-9d2e7c1f0a34
```
