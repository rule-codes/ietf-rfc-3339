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

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `IETF.RFC.3339.FullDate` (struct)
- `IETF.RFC.3339.FullDate.Error` (typealias)
- `IETF.RFC.3339.FullTime` (struct)
- `IETF.RFC.3339.FullTime.Error` (typealias)
- `IETF.RFC.3339.Offset` (struct)
- `IETF.RFC.3339.Offset.Error` (enum)
- `IETF.RFC.3339.PartialTime` (struct)
- `IETF.RFC.3339.PartialTime.Error` (typealias)
- `IETF.RFC.3339.StringWrapper` (struct)

## Left out

- Two-digit years, three-digit years and years such as ":0" from old software (section 3): obsolete.
- How a system finds its offset from UTC, by NTP, a gateway or asking the user (section 4.4): advice that code of this package cannot carry out.
- Dates shown in the form of the reader's locality (section 5.2): advice to applications.
- A space in place of the T (section 5.6, note): a choice of the application, which joins full-date and full-time itself; erratum 5783 calls the note unclear.
- The units second, minute, hour and day (section 2): they belong to rule-codes/time.
- The leap year rule as a function (section 2, appendix C): it belongs to rule-codes/calendar (`Calendar.Gregorian.isLeapYear`).
- The day of the week (section 5.4, appendix B): it belongs to rule-codes/calendar (`Calendar.Gregorian.Date.weekday`).
- The ISO 8601 grammar, durations and periods included (appendix A): it belongs to rule-codes/iso-8601, and the RFC calls it informational.
- The table of leap seconds, and not writing a leap second before it is announced (section 5.7, appendix D): the table is an excerpt that ends in 1998, so obsolete; the rest is advice.
- Sending times in UTC only, to hide the local time zone (section 7): advice; the default offset is Z.
