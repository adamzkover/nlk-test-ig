<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">

    <xsl:output method="xml" encoding="UTF-8" indent="yes"/>
    <xsl:strip-space elements="*"/>

    <!-- Passed in by the caller (e.g. the shell script); omitted from output when empty. -->
    <xsl:param name="cs-date" select="''"/>
    <!-- Set to 'true' to include all codes regardless of prefix (default: only NOR codes) -->
    <xsl:param name="includeAll" select="'true'"/>

    <xsl:template match="Nlk">
        <CodeSystem xmlns="http://hl7.org/fhir">
            <id value="nlk"/>
            <url value="urn:oid:2.16.578.1.12.4.1.1.7280"/>
            <name value="NLK"/>
            <title value="Norsk laboratoriekodeverk (NLK)"/>
            <status value="draft"/>
            <experimental value="true"/>
            <xsl:if test="string-length($cs-date) &gt; 0">
                <date value="{$cs-date}"/>
            </xsl:if>
            <description value="Norsk laboratoriekodeverk (NLK) generated from FAT for demonstration purposes at the Vitalis Hackathon 2026"/>
            <caseSensitive value="false"/>
            <content value="complete"/>
            <xsl:apply-templates select="code"/>
        </CodeSystem>
    </xsl:template>

    <xsl:template match="code">
        <xsl:variable name="code-value-raw" select="string(Kode)"/>
        <xsl:variable name="code-value">
            <xsl:call-template name="trim">
                <xsl:with-param name="s" select="$code-value-raw"/>
            </xsl:call-template>
        </xsl:variable>
        <!-- Skip codes where the raw Kode value has leading/trailing whitespace or does not start with "NOR" (unless $includeAll=true) -->
        <xsl:if test="string-length($code-value) &gt; 0 and $code-value = $code-value-raw and ($includeAll = 'true' or starts-with($code-value, 'NOR'))">
            <xsl:variable name="display-candidate">
                <xsl:choose>
                    <xsl:when test="string-length(string(Kodedefinisjon)) &gt; 0">
                        <xsl:value-of select="string(Kodedefinisjon)"/>
                    </xsl:when>
                    <xsl:when test="string-length(string(Norsk_bruksnavn)) &gt; 0">
                        <xsl:value-of select="string(Norsk_bruksnavn)"/>
                    </xsl:when>
                    <xsl:when test="string-length(string(Engelsk_bruksnavn)) &gt; 0">
                        <xsl:value-of select="string(Engelsk_bruksnavn)"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:value-of select="$code-value"/>
                    </xsl:otherwise>
                </xsl:choose>
            </xsl:variable>

            <xsl:variable name="display-trimmed">
                <xsl:call-template name="rtrim">
                    <xsl:with-param name="s" select="string($display-candidate)"/>
                </xsl:call-template>
            </xsl:variable>

            <concept xmlns="http://hl7.org/fhir">
                <code>
                    <xsl:attribute name="value">
                        <xsl:value-of select="$code-value"/>
                    </xsl:attribute>
                </code>
                <display>
                    <xsl:attribute name="value">
                        <xsl:value-of select="string($display-trimmed)"/>
                    </xsl:attribute>
                </display>
            </concept>
        </xsl:if>
    </xsl:template>

    <!-- Trim trailing space/tab/newline/CR/NBSP without touching interior whitespace. -->
    <xsl:template name="ltrim">
        <xsl:param name="s"/>
        <xsl:choose>
            <xsl:when test="string-length($s) = 0">
                <xsl:value-of select="$s"/>
            </xsl:when>
            <xsl:when test="contains(' &#x9;&#xA;&#xD;&#xA0;', substring($s, 1, 1))">
                <xsl:call-template name="ltrim">
                    <xsl:with-param name="s" select="substring($s, 2)"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$s"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="rtrim">
        <xsl:param name="s"/>
        <xsl:choose>
            <xsl:when test="string-length($s) = 0">
                <xsl:value-of select="$s"/>
            </xsl:when>
            <xsl:when test="contains(' &#x9;&#xA;&#xD;&#xA0;', substring($s, string-length($s), 1))">
                <xsl:call-template name="rtrim">
                    <xsl:with-param name="s" select="substring($s, 1, string-length($s) - 1)"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>
                <xsl:value-of select="$s"/>
            </xsl:otherwise>
        </xsl:choose>
    </xsl:template>

    <xsl:template name="trim">
        <xsl:param name="s"/>
        <xsl:variable name="rtrimmed">
            <xsl:call-template name="rtrim">
                <xsl:with-param name="s" select="$s"/>
            </xsl:call-template>
        </xsl:variable>
        <xsl:call-template name="ltrim">
            <xsl:with-param name="s" select="string($rtrimmed)"/>
        </xsl:call-template>
    </xsl:template>

</xsl:stylesheet>
