### Disclaimer

*NOT FOR CLINICAL USE*

This implementation guide is a demonstration project developed for the [Vitalis Hackathon 2026](https://hl7.se/fhir/vitalis-hackathon-2026/index.html) in Gothenburg, Sweden. It is intended solely to showcase terminology capabilities in HL7 FHIR.

This content:

* Is NOT validated for clinical use
* Is NOT approved or maintained by any regulatory authority
* Should NOT be used for any real healthcare decision-making
* Should NOT be used in production clinical environments
* Is provided "AS IS" without warranty of any kind

Healthcare professionals must rely on their clinical judgment and validated, approved systems for patient care decisions. The developers assume no liability for any consequences resulting from the use or misuse of this software.

### Background

The terminology used for the test is Norsk laboratoriekodeverk (NLK). NLK is based on the international terminology NPU (Nomenclature for Properties and Units). NPU codes are supplemented by national codes starting with `NOR` (ca. 1500 codes).

The NPU code system [is defined in FHIR](https://terminology.hl7.org/6.5.0/CodeSystem-NPU.html) and has the system URL `http://npu-terminology.org`. NPU is available in the FHIR terminology server ecosystem (display names are not found, but the terminology has at least one defined version). Tools like the IG Publisher can validate NPU codes using `tx.fhir.org`. Validation is also possible through the Nordic terminology server (TBC the request is routed to the appropriate server in the ecosystem):

```
https://tx-nordics.fhir.org/fhir/r4/CodeSystem/$lookup?system=http://npu-terminology.org&code=NPU28812
```

The Norwegian Directorate of Health [defines an OID node](https://www.helsedirektoratet.no/digitalisering-og-e-helse/e-helsestandarder-og-standardiseringstiltak/oid-identifikatorserier-i-helse-og-omsorgstjenesten) for terminologies published on the non-FHIR API mentioned above: `2.16.578.1.12.4.1.1`.

With the ID 7280 assigned to NLK, the OID for NLK becomes `2.16.578.1.12.4.1.1.7280`.

Codes in NLK (both NPU and non-NPU codes) are available on a non-FHIR API in [FAT](https://fat.kote.helsedirektoratet.no/index.html), individually or as a bulk download.

The Nordic terminology server doesn't recognize the Norwegian codes:

`https://tx-nordics.fhir.org/fhir/r4/CodeSystem/$lookup?system=http://npu-terminology.org&code=NOR05003`

`https://tx-nordics.fhir.org/fhir/r4/CodeSystem/$lookup?system=urn:oid:2.16.578.1.12.4.1.1.7280&code=NOR05003`

### NLK-on-FHIR

During the hackathon:

* Created a script for downloading the code system from FAT
* Converted the custom XML download to a FHIR CodeSystem
* Defined a ValueSet with all codes from NPU and the new code system
* Created an Observation profile that requires binding to this value set
* Created example instances for the profile

Next steps:

* FHIR should be available as an export format
* NLK should be imported into the Nordic (or a national) FHIR terminology server
