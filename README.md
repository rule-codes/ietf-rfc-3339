# ietf-rfc-3339

An independent implementation of IETF RFC 3339. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you read or write Internet timestamps such as 2024-11-22T14:30:00Z, as found in JSON APIs, logs and feeds.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Besides its own tests, this package is covered by the public test data of test262.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main")`
- `.product(name: "IETF RFC 3339", package: "ietf-rfc-3339")`
- `.product(name: "IETF RFC 3339 Standard Library Integration", package: "ietf-rfc-3339")`
- `.product(name: "IETF RFC 3339 ISO 8601", package: "ietf-rfc-3339")`, which needs `traits: ["ISO_8601"]` on the `.package` line
- `.product(name: "IETF RFC 3339 RFC 5322", package: "ietf-rfc-3339")`, which needs `traits: ["RFC_5322"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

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

- Section 2: in another package: rule-codes/time has second, minute, hour and day, and rule-codes/calendar has the leap year; Z and the timestamp are shown here at sections 4.3 and 5.6
- Section 4.1: advice that code cannot carry out. It recommends UTC and names no rule for a program; UTC is the offset of a DateTime made without one.
- Section 4.4: advice that code cannot carry out. It tells a system with a clock in local time how to learn its offset: by NTP, through a gateway or by asking the user. A text without an offset is refused, as section 1 shows.
- Section 5: advice that code cannot carry out. One sentence that introduces sections 5.1 to 5.8.
- Section 5.2: advice that code cannot carry out. It asks an application to show a date in the form of the reader's locality.
- Section 5.3: advice that code cannot carry out. It says why the format has one option only, the fraction of a second, which is shown at the rule time-secfrac.
- Section 5.4: advice that code cannot carry out. It says why the format has no day of the week.
- Section 5.5: advice that code cannot carry out. It says why the format is a small part of ISO 8601.
- Section 7: advice that code cannot carry out. It leaves to a site whether it writes times in UTC only, to hide its local time zone.
- Appendix A and the rules `date-century`, `date-decade`, `date-subdecade`, `date-year`, `date-wday`, `date-yday`, `date-week`, `datepart-fullyear`, `datepart-wkyear`, `datespec-full`, `datespec-year`, `datespec-week`, `datespec-yday`, `date`, `time-fraction`, `time-zone`, `timespec-hour`, `timespec-base`, `time`, `iso-date-time`, `dur-week`, `duration`, `dur-second`, `dur-minute`, `dur-hour`, `dur-time`, `dur-day`, `dur-month`, `dur-year`, `dur-date`, `period-explicit`, `period-start`, `period-end` and `period`: in another package: rule-codes/iso-8601-1, by the present edition of ISO 8601, which writes a year with four digits; the RFC calls this grammar informational
- The rules `datepart-ptyear`, `dateopt-century`, `dateopt-fullyear`, `dateopt-year`, `dateopt-month`, `dateopt-week`, `datespec-month`, `datespec-mday`, `datespec-wday`, `timeopt-hour`, `timeopt-minute`, `timespec-minute` and `timespec-second`: obsolete. Forms with a hyphen in place of a missing part. ISO 8601 dropped them in its edition of 2004.
- Appendix B: in another package: rule-codes/calendar has the day of the week, Calendar.Gregorian.Date.weekday
- Appendix C: in another package: rule-codes/calendar, Calendar.Gregorian.isLeapYear
- Appendix D: obsolete. Its table of leap seconds is an excerpt that ends in 1998. The form 23:59:60Z and its shift by the offset are shown at section 5.7.
