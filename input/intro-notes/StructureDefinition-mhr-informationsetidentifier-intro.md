### Usage notes

Use this identifier to group resource records that represent the same logical information, such as different versions or representations. Resources are not members of the same set solely because they concern the same patient, episode, or workflow. The information set identifier groups resources; it does not, by itself, establish their version order, provenance, current status, or access permissions.

To support MHR indexing and retrieval mechanisms, the identifier value **SHALL** be globally unique and conform to the dotted-decimal OID format. The profile enforces OID arc syntax, including the first-arc range (`0`–`2`) and the second-arc range (`0`–`39` when the first arc is `0` or `1`).

For example, `0.39.1`, `1.39.1`, and `2.25.123` are syntactically valid; `0.40.1`, `1.40.1`, `2.05.1`, and UUID strings are not. Any MHR-specific OID length limit remains to be confirmed.
