# ietf-rfc-3339

Use this package when you read or write Internet timestamps such as 2024-11-22T14:30:00Z, as found in JSON APIs, logs and feeds.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main")`
- `.product(name: "IETF RFC 3339", package: "ietf-rfc-3339")`
- `.product(name: "IETF RFC 3339 Standard Library Integration", package: "ietf-rfc-3339")`
- `.product(name: "IETF RFC 3339 ISO 8601", package: "ietf-rfc-3339")`, which needs `traits: ["ISO_8601"]` on the `.package` line
- `.product(name: "IETF RFC 3339 RFC 5322", package: "ietf-rfc-3339")`, which needs `traits: ["RFC_5322"]` on the `.package` line

## Products

- `IETF RFC 3339` (library)
- `IETF RFC 3339 Standard Library Integration` (library)
- `IETF RFC 3339 ISO 8601` (library)
- `IETF RFC 3339 RFC 5322` (library)

## Traits

- `ISO_8601`
- `RFC_5322`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3339

- `IETF.RFC.3339` (enum)
- `IETF.RFC.3339.DateTime` (struct)
- `IETF.RFC.3339.DateTime.Error` (enum)
- `IETF.RFC.3339.Offset` (struct)
- `IETF.RFC.3339.Offset.Error` (enum)
- `IETF.RFC.3339.StringWrapper` (struct)
- `IETF.RFC.3339.TimeWrapper` (struct)
