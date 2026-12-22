---
description: >-
  Server locale settings control the language for date and time functions via
  lc_time_names and the language for error messages via lc_messages.
---

# Server Locale

The [lc\_time\_names](../../../../../server-management/variables-and-modes/server-system-variables.md#lc_time_names) server system variable sets the language used by the date and time functions [DAYNAME()](../../../../sql-functions/date-time-functions/dayname.md), [MONTHNAME()](../../../../sql-functions/date-time-functions/monthname.md), and [DATE\_FORMAT()](../../../../sql-functions/date-time-functions/date_format.md), and the [lc\_messages](../../../../../server-management/variables-and-modes/server-system-variables.md#lc_messages) sets the language for error messages.

The list of the locales supported by the current MariaDB installation can be obtained via the [LOCALES](locales-plugin.md) plugin.

MariaDB supports the following locale values:

| Locale | Language          | Territory                                                                                                                                                                                                                                                     |
| ------ | ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ar\_AE | Arabic            | United Arab Emirates                                                                                                                                                                                                                                          |
| ar\_BH | Arabic            | Bahrain                                                                                                                                                                                                                                                       |
| ar\_DZ | Arabic            | Algeria                                                                                                                                                                                                                                                       |
| ar\_EG | Arabic            | Egypt                                                                                                                                                                                                                                                         |
| ar\_IN | Arabic            | Iran                                                                                                                                                                                                                                                          |
| ar\_IQ | Arabic            | Iraq                                                                                                                                                                                                                                                          |
| ar\_JO | Arabic            | Jordan                                                                                                                                                                                                                                                        |
| ar\_KW | Arabic            | Kuwait                                                                                                                                                                                                                                                        |
| ar\_LB | Arabic            | Lebanon                                                                                                                                                                                                                                                       |
| ar\_LY | Arabic            | Libya                                                                                                                                                                                                                                                         |
| ar\_MA | Arabic            | Morocco                                                                                                                                                                                                                                                       |
| ar\_OM | Arabic            | Oman                                                                                                                                                                                                                                                          |
| ar\_QA | Arabic            | Qatar                                                                                                                                                                                                                                                         |
| ar\_SA | Arabic            | Saudi Arabia                                                                                                                                                                                                                                                  |
| ar\_SD | Arabic            | Sudan                                                                                                                                                                                                                                                         |
| ar\_SY | Arabic            | Syria                                                                                                                                                                                                                                                         |
| ar\_TN | Arabic            | Tunisia                                                                                                                                                                                                                                                       |
| ar\_YE | Arabic            | Yemen                                                                                                                                                                                                                                                         |
| as\_IN | Assamese          | India (from MariaDB 12.3.2) |
| az\_AZ | Azerbaijani       | Azerbaijan (from MariaDB 12.3.2) |
| be\_BY | Belarusian        | Belarus                                                                                                                                                                                                                                                       |
| bg\_BG | Bulgarian         | Bulgaria                                                                                                                                                                                                                                                      |
| bn\_BD | Bangla            | Bangladesh (from MariaDB 12.3.2) |
| bs\_Latn\_BA | Bosnian (Latin)   | Bosnia and Herzegovina (from MariaDB 12.3.2) |
| ca\_ES | Catalan           | Catalan                                                                                                                                                                                                                                                       |
| cs\_CZ | Czech             | Czech Republic                                                                                                                                                                                                                                                |
| da\_DK | Danish            | Denmark                                                                                                                                                                                                                                                       |
| de\_AT | German            | Austria                                                                                                                                                                                                                                                       |
| de\_BE | German            | Belgium                                                                                                                                                                                                                                                       |
| de\_CH | German            | Switzerland                                                                                                                                                                                                                                                   |
| de\_DE | German            | Germany                                                                                                                                                                                                                                                       |
| de\_LU | German            | Luxembourg                                                                                                                                                                                                                                                    |
| dv\_MV | Divehi            | Maldives (from MariaDB 12.3.2) |
| el\_GR | Greek             | Greece                                                                                                                                                                                                                                                        |
| en\_AU | English           | Australia                                                                                                                                                                                                                                                     |
| en\_CA | English           | Canada                                                                                                                                                                                                                                                        |
| en\_GB | English           | United Kingdom                                                                                                                                                                                                                                                |
| en\_IN | English           | India                                                                                                                                                                                                                                                         |
| en\_NZ | English           | New Zealand                                                                                                                                                                                                                                                   |
| en\_PH | English           | Philippines                                                                                                                                                                                                                                                   |
| en\_US | English           | United States                                                                                                                                                                                                                                                 |
| en\_ZA | English           | South Africa                                                                                                                                                                                                                                                  |
| en\_ZW | English           | Zimbabwe                                                                                                                                                                                                                                                      |
| es\_AR | Spanish           | Argentina                                                                                                                                                                                                                                                     |
| es\_BO | Spanish           | Bolivia                                                                                                                                                                                                                                                       |
| es\_CL | Spanish           | Chile                                                                                                                                                                                                                                                         |
| es\_CO | Spanish           | Columbia                                                                                                                                                                                                                                                      |
| es\_CR | Spanish           | Costa Rica                                                                                                                                                                                                                                                    |
| es\_DO | Spanish           | Dominican Republic                                                                                                                                                                                                                                            |
| es\_EC | Spanish           | Ecuador                                                                                                                                                                                                                                                       |
| es\_ES | Spanish           | Spain                                                                                                                                                                                                                                                         |
| es\_GT | Spanish           | Guatemala                                                                                                                                                                                                                                                     |
| es\_HN | Spanish           | Honduras                                                                                                                                                                                                                                                      |
| es\_MX | Spanish           | Mexico                                                                                                                                                                                                                                                        |
| es\_NI | Spanish           | Nicaragua                                                                                                                                                                                                                                                     |
| es\_PA | Spanish           | Panama                                                                                                                                                                                                                                                        |
| es\_PE | Spanish           | Peru                                                                                                                                                                                                                                                          |
| es\_PR | Spanish           | Puerto Rico                                                                                                                                                                                                                                                   |
| es\_PY | Spanish           | Paraguay                                                                                                                                                                                                                                                      |
| es\_SV | Spanish           | El Salvador                                                                                                                                                                                                                                                   |
| es\_US | Spanish           | United States                                                                                                                                                                                                                                                 |
| es\_UY | Spanish           | Uruguay                                                                                                                                                                                                                                                       |
| es\_VE | Spanish           | Venezuela                                                                                                                                                                                                                                                     |
| et\_EE | Estonian          | Estonia                                                                                                                                                                                                                                                       |
| eu\_ES | Basque            | Basque                                                                                                                                                                                                                                                        |
| fa\_AF | Dari              | Afghanistan (from MariaDB 12.3.2) |
| fa\_IR | Persian           | Iran (from MariaDB 12.3.2) |
| fi\_FI | Finnish           | Finland                                                                                                                                                                                                                                                       |
| fo\_FO | Faroese           | Faroe Islands                                                                                                                                                                                                                                                 |
| fr\_BE | French            | Belgium                                                                                                                                                                                                                                                       |
| fr\_CA | French            | Canada                                                                                                                                                                                                                                                        |
| fr\_CH | French            | Switzerland                                                                                                                                                                                                                                                   |
| fr\_FR | French            | France                                                                                                                                                                                                                                                        |
| fr\_LU | French            | Luxembourg                                                                                                                                                                                                                                                    |
| ga\_IE | Irish             | Ireland (from MariaDB 12.3.2) |
| gl\_ES | Galician          | Galician                                                                                                                                                                                                                                                      |
| gu\_IN | Gujarati          | India                                                                                                                                                                                                                                                         |
| he\_IL | Hebrew            | Israel                                                                                                                                                                                                                                                        |
| hi\_IN | Hindi             | India                                                                                                                                                                                                                                                         |
| hr\_HR | Croatian          | Croatia                                                                                                                                                                                                                                                       |
| hu\_HU | Hungarian         | Hungary                                                                                                                                                                                                                                                       |
| hy\_AM | Armenian          | Armenia (from MariaDB 12.3.2) |
| id\_ID | Indonesian        | Indonesia                                                                                                                                                                                                                                                     |
| is\_IS | Icelandic         | Iceland                                                                                                                                                                                                                                                       |
| it\_CH | Italian           | Switzerland                                                                                                                                                                                                                                                   |
| it\_IT | Italian           | Italy                                                                                                                                                                                                                                                         |
| ja\_JP | Japanese          | Japan                                                                                                                                                                                                                                                         |
| ka\_GE | Georgian          | Georgia (From [MariaDB 10.11.3](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/10.11/10.11.3))                                                                                                                                               |
| kk\_Cyrl\_KZ | Kazakh (Cyrillic) | Kazakhstan (from MariaDB 12.3.2) |
| km\_KH | Khmer             | Cambodia (from MariaDB 12.3.2) |
| kn\_IN | Kannada           | India (from MariaDB 12.3.2) |
| ko\_KR | Korean            | Republic of Korea                                                                                                                                                                                                                                             |
| lo\_LA | Lao               | Laos (from MariaDB 12.3.2) |
| lt\_LT | Lithuanian        | Lithuania                                                                                                                                                                                                                                                     |
| lv\_LV | Latvian           | Latvia                                                                                                                                                                                                                                                        |
| mk\_MK | Macedonian        | FYROM                                                                                                                                                                                                                                                         |
| ml\_IN | Malayalam         | India (from MariaDB 12.3.2) |
| mn\_MN | Mongolia          | Mongolian                                                                                                                                                                                                                                                     |
| mr\_IN | Marathi           | India (from MariaDB 12.3.2) |
| ms\_MY | Malay             | Malaysia                                                                                                                                                                                                                                                      |
| mt\_MT | Maltese           | Malta (from MariaDB 12.3.2) |
| nb\_NO | Norwegian(Bokmål) | Norway                                                                                                                                                                                                                                                        |
| ne\_NP | Nepali            | Nepal (from MariaDB 12.3.2) |
| nl\_BE | Dutch             | Belgium                                                                                                                                                                                                                                                       |
| nl\_NL | Dutch             | The Netherlands                                                                                                                                                                                                                                               |
| no\_NO | Norwegian         | Norway                                                                                                                                                                                                                                                        |
| or\_IN | Oriya             | India (from MariaDB 12.3.2) |
| pa\_IN | Punjabi           | India (from MariaDB 12.3.2) |
| pl\_PL | Polish            | Poland                                                                                                                                                                                                                                                        |
| pt\_BR | Portuguese         | Brazil                                                                                                                                                                                                                                                        |
| pt\_PT | Portuguese         | Portugal                                                                                                                                                                                                                                                      |
| rm\_CH | Romansh           | Switzerland                                                                                                                                                                                                                                                   |
| ro\_RO | Romanian          | Romania                                                                                                                                                                                                                                                       |
| ru\_RU | Russian           | Russia                                                                                                                                                                                                                                                        |
| ru\_UA | Russian           | Ukraine                                                                                                                                                                                                                                                       |
| si\_LK | Sinhala           | Sri Lanka (from MariaDB 12.3.2) |
| sk\_SK | Slovak            | Slovakia                                                                                                                                                                                                                                                      |
| sl\_SI | Slovenian         | Slovenia                                                                                                                                                                                                                                                      |
| sq\_AL | Albanian          | Albania                                                                                                                                                                                                                                                       |
| sr\_Cyrl\_RS | Serbian (Cyrillic) | Serbia (from MariaDB 12.3.2) |
| sr\_Latn\_RS | Serbian (Latin)   | Serbia (from MariaDB 12.3.2) |
| sr\_RS | Serbian           | Serbia |
| sr\_YU | Serbian           | Serbia (removed in MariaDB 11.3; use sr\_RS instead) |
| sv\_FI | Swedish           | Finland                                                                                                                                                                                                                                                       |
| sv\_SE | Swedish           | Sweden                                                                                                                                                                                                                                                        |
| sw\_KE | Swahili           | Kenya (from [MariaDB 11.1.2](https://app.gitbook.com/s/aEnK0ZXmUbJzqQrTjFyb/community-server/old-releases/11.1/11.1.2))                                                                                                                                       |
| ta\_IN | Tamil             | India                                                                                                                                                                                                                                                         |
| te\_IN | Telugu            | India                                                                                                                                                                                                                                                         |
| th\_TH | Thai              | Thailand                                                                                                                                                                                                                                                      |
| tk\_TM | Turkmen           | Turkmenistan (from MariaDB 12.3.2) |
| tr\_TR | Turkish           | Turkey                                                                                                                                                                                                                                                        |
| uk\_UA | Ukrainian         | Ukraine                                                                                                                                                                                                                                                       |
| ur\_PK | Urdu              | Pakistan                                                                                                                                                                                                                                                      |
| uz\_Cyrl\_UZ | Uzbek (Cyrillic)  | Uzbekistan (from MariaDB 12.3.2) |
| uz\_Latn\_UZ | Uzbek (Latin)     | Uzbekistan (from MariaDB 12.3.2) |
| vi\_VN | Vietnamese        | Vietnam                                                                                                                                                                                                                                                        |
| zh\_CN | Chinese           | China                                                                                                                                                                                                                                                         |
| zh\_HK | Chinese           | Hong Kong                                                                                                                                                                                                                                                     |
| zh\_TW | Chinese           | Taiwan Province of China                                                                                                                                                                                                                                      |

## Examples

Setting the [lc\_time\_names](../../../../../server-management/variables-and-modes/server-system-variables.md#lc_time_names) and [lc\_messages](../../../../../server-management/variables-and-modes/server-system-variables.md#lc_messages) variables to localize the units of date and time, and the server error messages.

```sql
SELECT DAYNAME('2013-04-01'), MONTHNAME('2013-04-01');
+-----------------------+-------------------------+
| DAYNAME('2013-04-01') | MONTHNAME('2013-04-01') |
+-----------------------+-------------------------+
| Monday                | April                   |
+-----------------------+-------------------------+

SET lc_time_names = 'fr_CA';

SELECT DAYNAME('2013-04-01'), MONTHNAME('2013-04-01');
+-----------------------+-------------------------+
| DAYNAME('2013-04-01') | MONTHNAME('2013-04-01') |
+-----------------------+-------------------------+
| lundi                 | avril                   |
+-----------------------+-------------------------+

SELECT blah;
ERROR 1054 (42S22): Unknown column 'blah' in 'SELECT'

SET lc_messages = 'nl_NL';

SELECT blah;
ERROR 1054 (42S22): Onbekende kolom 'blah' in SELECT
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
