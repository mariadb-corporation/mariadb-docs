---
description: >-
  These events record row-level changes (WRITE, UPDATE, DELETE) for replication,
  with versions supporting different column counts and compression.
---

# ROWS\_EVENT\_V1/V2, ROWS\_COMPRESSED\_EVENT\_V1

A `ROWS_EVENT_V1` is written for row-based replication if data is inserted, deleted or updated.

A `ROWS_EVENT` (version 2) is written for row based replication if data is inserted, deleted or updated. MariaDB Server doesn't send version 2 row events.

## Row Event Processing

Row events are written in event groups. A group starts with a [GTID_EVENT](gtid_event.md) and ends with an [XID_EVENT](xid_event.md) or a `COMMIT` [QUERY_EVENT](query_event.md). A group can contain several statements. Each statement that is logged in row format is written as follows:

1. An [ANNOTATE_ROWS_EVENT](annotate_rows_event.md) with the text of the statement, if `binlog_annotate_row_events` is `ON` (the default).
2. A [TABLE_MAP_EVENT](table_map_event.md) for each table that the statement can change, including tables changed only by triggers. Some of these tables might have no row events.
3. One or more row events. Each row event refers to a table map by its table ID. The last row event of the statement has the `STMT_END_F` flag (`0x0001`) set.

After the event with `STMT_END_F`, the statement's table maps are no longer used. The next statement writes its own table maps, so table maps are never reused across statements. The server assigns a table ID when it loads the table's definition, so the same table can get a different ID later. Don't use the table ID to identify a table across statements. Use the database and table names in the table map instead.

## Event types

| Event                               | Details                                      |
| ----------------------------------- | -------------------------------------------- |
| WRITE\_ROWS\_EVENT\_V1              | Insert new row.                              |
| UPDATE\_ROWS\_EVENT\_V1             | Update existing row.                         |
| DELETE\_ROWS\_EVENT\_V1             | Delete existing row.                         |
| WRITE\_ROWS\_COMPRESSED\_EVENT\_V1  | Insert new row.                              |
| UPDATE\_ROWS\_COMPRESSED\_EVENT\_V1 | Update existing row.                         |
| DELETE\_ROWS\_COMPRESSED\_EVENT\_V1 | Delete existing row.                         |
| WRITE\_ROWS\_EVENT                  | Insert new row (version 2, MySQL only).      |
| UPDATE\_ROWS\_EVENT                 | Update existing row (version 2, MySQL only). |
| DELETE\_ROWS\_EVENT                 | Delete existing row (version 2, MySQL only). |

## Header

* `WRITE_ROWS_EVENT_V1`: Event Type is 23 (0x17).
* `UPDATE_ROWS_EVENT_V1`: Event Type is 24 (0x18).
* `DELETE_ROWS_EVENT_V1`: Event Type is 25 (0x19).
* `WRITE_ROWS_EVENT`: Event Type is 30 (0x1E).
* `UPDATE_ROWS_EVENT`: Event Type is 31 (0x1F).
* `DELETE_ROWS_EVENT`: Event Type is 32 (0x20).
* `WRITE_ROWS_COMPRESSED_EVENT_V1`: Event Type is 166 (0xA6).
* `UPDATE_ROWS_COMPRESSED_EVENT_V1`: Event Type is 167 (0xA7).
* `DELETE_ROWS_COMPRESSED_EVENT_V1`: Event Type is 168 (0xA8).
* `WRITE_ROWS_COMPRESSED_EVENT`: Event Type is 169 (0xA9).
* `UPDATE_ROWS_COMPRESSED_EVENT`: Event Type is 170 (0xAA).
* `DELETE_ROWS_COMPRESSED_EVENT`: Event Type is 171 (0xAB).

The event types 169 to 171 are the compressed form of the version 2 row events. They are reserved in MariaDB Server, which doesn't write them.

## Fields

* [uint<6>](../protocol-data-types.md#fixed-length-integers) The table id.
* [uint<2>](../protocol-data-types.md#fixed-length-integers) Flags.
* If `rows_event` is version 2:
  * [uint<2>](../protocol-data-types.md#fixed-length-integers) Extra data length.
  * [string\<len>](../protocol-data-types.md#fixed-length-strings) Extra data.
* [uint\<lenenc>](../protocol-data-types.md#length-encoded-integers) Number of columns.
* [byte\<n>](../protocol-data-types.md#fixed-length-bytes) Columns used. n = (number\_of\_columns + 7)/8.
* If (event\_type == `UPDATE_ROWS_EVENT_v1`):
  * [byte](../protocol-data-types.md#fixed-length-bytes) Columns used (Update). n = (number\_of\_columns + 7)/8.
* If `*_COMPRESSED_EVENT_V1`, the rest of the event is [compressed](2-binlog-event-header.md#compressed-binlog-events). The following fields come before the compressed data, which contains the null bitmaps and column data of all rows:
  * byte<1> header.
    * algorithm: (header & 0x70) >> 4 (always 0=zlib).
    * header\_size: header & 0x07.
  * byte\<header\_size> uncompressed length, most significant byte first.
* [byte\<n>](../protocol-data-types.md#fixed-length-bytes) Null Bitmap (n = (number\_of\_columns + 7)/8).
* [string\<len>](../protocol-data-types.md#fixed-length-strings) Column data. The length needs to be calculated by checking the column types from referring `TABLE_MAP_EVENT`.
* If (event\_type == `UPDATE_ROWS_EVENT_v1` ):
  * [byte\<n>](../protocol-data-types.md#fixed-length-bytes) Null Bitmap\_Update. n = (number\_of\_columns + 7)/8.
  * [string\<len>](../protocol-data-types.md#fixed-length-strings)
  * [g](../protocol-data-types.md#fixed-length-strings) Update Column data. The length needs to be calculated by checking the used columns bitmap and column types from referring `TABLE_MAP_EVENT`.

### Table ID

Table id refers to a table defined by [TABLE\_MAP\_EVENT](table_map_event.md). The special value `0xFFFFFF` should have "end of statement flag" (`0x0001`) set and indicates that table maps can be freed.

#### Flags

| Flag   | Details                                         |
| ------ | ----------------------------------------------- |
| 0x0001 | End of statement.                               |
| 0x0002 | No foreign key checks.                          |
| 0x0004 | No unique key checks.                           |
| 0x0008 | Indicates that rows in this event are complete. |
| 0x0010 | No check constraints.                           |

#### Extra data length (version 2)

The length of extra data.

#### Extra data (version 2)

Extra data, length is extra data length `-2`.

## Column Data Formats

The row data is stored in a packed format where each field is encoded in a particular format. The encoding is almost identical to the binary protocol but there are a few differences.

The field metadata is stored in the metadata block of the [TABLE\_MAP\_EVENT](table_map_event.md). The metadata is required to decode the events. The following list shows number of bytes a field uses from the metadata block.

* 2 bytes
  * MYSQL\_TYPE\_BIT
  * MYSQL\_TYPE\_ENUM
  * MYSQL\_TYPE\_SET
  * MYSQL\_TYPE\_NEWDECIMAL
  * MYSQL\_TYPE\_DECIMAL
  * MYSQL\_TYPE\_VARCHAR
  * MYSQL\_TYPE\_VARCHAR\_COMPRESSED
  * MYSQL\_TYPE\_VAR\_STRING
  * MYSQL\_TYPE\_STRING
* 1 byte
  * MYSQL\_TYPE\_TINY\_BLOB
  * MYSQL\_TYPE\_MEDIUM\_BLOB
  * MYSQL\_TYPE\_LONG\_BLOB
  * MYSQL\_TYPE\_BLOB
  * MYSQL\_TYPE\_BLOB\_COMPRESSED
  * MYSQL\_TYPE\_TIMESTAMP2
  * MYSQL\_TYPE\_DATETIME2
  * MYSQL\_TYPE\_TIME2
  * MYSQL\_TYPE\_FLOAT
  * MYSQL\_TYPE\_DOUBLE

The types that aren't listed here do not store data in the metadata block.

### Simple Types

| Type                  | Details                                                  |
| --------------------- | -------------------------------------------------------- |
| MYSQL\_TYPE\_NULL     | Bit set in null bitmap, no value in row data.            |
| MYSQL\_TYPE\_TINY     | 1 byte integer.                                          |
| MYSQL\_TYPE\_YEAR     | 1 byte integer (year = value + 1900).                    |
| MYSQL\_TYPE\_SHORT    | 2 byte integer.                                          |
| MYSQL\_TYPE\_INT24    | 3 byte integer.                                          |
| MYSQL\_TYPE\_LONG     | 4 byte integer.                                          |
| MYSQL\_TYPE\_LONGLONG | 8 byte integer.                                          |
| MYSQL\_TYPE\_FLOAT    | 4 byte floating-point value (stored as a C float type).  |
| MYSQL\_TYPE\_DOUBLE   | 8 byte floating-point value (stored as a C double type). |

#### `MYSQL_TYPE_BLOB` and other blob types

Stored as a length-encoded string where the string is preceded by a variable-sized integer that stores the length of the blob. The size of the preceding integer in bytes is stored as a one byte integer in the table metadata that is a part of the table map event.

For example, if the value 4 is stored in the table metadata, the length is stored as a 4 byte integer (for instance, `uint32_t`) followed by the data.

The exact `column_type` can be determined by the metadata length:

| Length | Type                      |
| ------ | ------------------------- |
| 1      | MYSQL\_TYPE\_TINY\_BLOB   |
| 2      | MYSQL\_TYPE\_BLOB         |
| 3      | MYSQL\_TYPE\_MEDIUM\_BLOB |
| 4      | MYSQL\_TYPE\_LONG\_BLOB   |

#### `MYSQL_TYPE_STRING`, `MYSQL_TYPE_SET` and `MYSQL_TYPE_ENUM`

Stored as a fixed-length string with the length of the string stored in the second byte of the table metadata. All three of these types are stored as `MYSQL_TYPE_STRING` in the binlog and the real type of the field is stored in the first byte of the metadata.

#### `MYSQL_TYPE_VARCHAR` and other variable length string types

Stored as a length-encoded string where the string is preceded by a variable-sized integer that stores the length of the string. The field length is stored as a two byte integer in the table metadata.

If the field length is larger than 255, the string length is stored as a two byte integer. If the value is equal to or less than 255, the string length is stored as a one byte integer.

#### `MYSQL_TYPE_VARCHAR_COMPRESSED` and `MYSQL_TYPE_BLOB_COMPRESSED`

These types are used for columns with the [COMPRESSED](../../../ha-and-performance/optimization-and-tuning/optimization-and-tuning-compression/storage-engine-independent-column-compression.md) attribute. They occur only in the binary log. In result sets, the server sends the uncompressed value with the regular column type.

| Value      | Type                             | Column types                         |
| ---------- | -------------------------------- | ------------------------------------ |
| 140 (0x8C) | MYSQL\_TYPE\_BLOB\_COMPRESSED    | `BLOB` and `TEXT` types of all sizes |
| 141 (0x8D) | MYSQL\_TYPE\_VARCHAR\_COMPRESSED | `VARCHAR` and `VARBINARY`            |

The value starts with a length, which is stored in the same way as for `MYSQL_TYPE_BLOB` and `MYSQL_TYPE_VARCHAR`. It is the number of bytes that follow, including the compression header. For an empty string, the length is `0` and nothing follows. Other values have this structure:

* [uint<1>](../protocol-data-types.md#fixed-length-integers) Compression header:
  * Bits 4 to 7 (`0xF0`): Compression method. `0` = not compressed, `8` = zlib.
  * Bit 3 (`0x08`): Set if the compressed data is a raw DEFLATE stream, without the zlib header and checksum.
  * Bits 0 to 2 (`0x07`): Number of bytes in the uncompressed length (`1` to `4`).
* If the compression method is `8`:
  * [byte\<n>](../protocol-data-types.md#fixed-length-bytes) Uncompressed length, most significant byte first.
* [byte\<n>](../protocol-data-types.md#fixed-length-bytes) The data. If the compression method is `0`, this is the value itself.

Bits 0 to 3 are used only if the compression method is `8`.

The server doesn't compress values that are shorter than [column\_compression\_threshold](../../../ha-and-performance/optimization-and-tuning/optimization-and-tuning-compression/storage-engine-independent-column-compression.md#column_compression_threshold), or values that compression doesn't make smaller. It writes a raw DEFLATE stream unless [column\_compression\_zlib\_wrap](../../../ha-and-performance/optimization-and-tuning/optimization-and-tuning-compression/storage-engine-independent-column-compression.md#column_compression_zlib_wrap) is `ON`. Different rows of the same table can use different formats, because both variables can be set for each session.

The following statements write a row event with two rows:

```sql
CREATE TABLE t1 (
  c1 VARCHAR(300) COMPRESSED,
  c2 BLOB COMPRESSED
) CHARACTER SET latin1;

INSERT INTO t1 VALUES (REPEAT('a', 200), 'short'), ('', NULL);
```

The row data is:

```
fc 08 00 89 c8 4b 4c 1c  1e 00 00 06 00 00 73 68  .....KL.......sh
6f 72 74 fe 00 00                                 ort...
```

* First row:
  * Null bitmap\[1] = fc => no `NULL` values.
  * Length of c1\[2] = 08 00 => 8. The length has 2 bytes, because the metadata value of the column is 301.
  * Compression header\[1] = 89 => zlib, raw DEFLATE stream, 1 byte for the uncompressed length.
  * Uncompressed length\[1] = c8 => 200.
  * Compressed data\[6] = 4b 4c 1c 1e 00 00 => 200 times `a`.
  * Length of c2\[2] = 06 00 => 6.
  * Compression header\[1] = 00 => not compressed.
  * Data\[5] = 73 68 6f 72 74 => `short`.
* Second row:
  * Null bitmap\[1] = fe => c2 is `NULL`.
  * Length of c1\[2] = 00 00 => empty string.

#### `MYSQL_TYPE_DATETIME`

This field type is only used in MariaDB if the global variable `mysql56_temporal_format` is set to `OFF`.\
Stored as an 8 byte value with the values stored as multiples of 100. This means that the stored value is in the format `YYYYMMDDHHMMSS` , and can be extracted by repeatedly calculating the remainder of dividing the value by 100 and dividing the value by 100. The following pseudo-code demonstrates extracting the value.

```
value = read_8_byte_value(row_data)
date_val= value / 1000000
time_val= value % 1000000

year = (date_val / 100) / 100
month = (date_val / 100) % 100
day = date_val % 100
hour= (time_val / 100) / 100
minute = (time_val / 100) % 100
second = time_val % 100
```

#### `MYSQL_TYPE_TIME`

This field type is only used in MariaDB if the global variable `mysql56_temporal_format` is set to `OFF`.\
Stored as a 3 byte value with the values stored as multiples of 100. This means that the stored value is in the format `HHMMSS` and can be extracted in the same way a `MYSQL_TYPE_DATETIME` is extracted. The following pseudo-code demonstrates extracting the value.

```
time_val = read_3_byte_value(row_data); /* myisam pack format */
hour= (time_val / 100) / 100;
minute = (time_val / 100) % 100;
second = time_val % 100;
```

#### `MYSQL_TYPE_DATETIME2`

Stored as 4-byte value The number of decimals for the fractional part is stored in the table metadata as a one byte value. The number of bytes that follow the 5 byte datetime value can be calculated with the following formula: `(decimals + 1) / 2` .

```
val = read_5_byte_value(row_data) - 0x8000000000
d_val= val >> 17;
t_val = val % (1 << 17);

day= d_val % (1 << 5);
month= (d_val >> 5) % 13;
year= (d_val >> 5) / 13;
second= t_val % (1 << 6);
minute= (t_val >> 6) % (1 << 6);
hour= (t_val)(time_part >> 12);
```

#### `MYSQL_TYPE_TIME2`

Stored as 3-byte value. The number of decimals for the fractional part is stored in the table metadata as a one byte value. The number of bytes that follow the 3 byte time value can be calculated with the following formula: `(decimals + 1) / 2` .

```
t_val = read_3_byte_value(row_data) - 0x800000
if (t_val < 0)
{
  signed= 1;
  t_val= - tval;
}
hour= (t_val >> 12) % (1 << 10);
minute= (t_val >> 6) % (1 << 6);
second= t_val % (1 << 6);
```

#### `MYSQL_TYPE_TIMESTAMP2`

Stored as a 4 byte UNIX timestamp (number of seconds since 00:00, Jan 1 1970 UTC) followed by the fractional second parts. The number of decimals for the fractional part is stored in the table metadata as a one byte value. The number of bytes that follow the 4 byte timestamp can be calculated with the following formula: `(decimals + 1) / 2`

Microseconds for `MYSQL_TYPE_DATETIME2`, `MYSQL_TYPE_TIME2` , and `MYSQL_TYPE_TIMESTAMP` .

```
len = (decimals + 1) / 2
  val= read_len_byte_value(row_data)
  llen= 0: microseconds= 0
  len = 1 or 2: microseconds = val * 10000
  len = 3 or 4: microseconds = 2-bytes val in myisam pack format
  len = 5 or 6: microseconds = 3-bytes val in myisam pack format
```

#### `MYSQL_TYPE_DATE`

Stored as a 3 byte value where bits 1 to 5 store the day, bits 6 to 9 store the month and the remaining bits store the year.

#### `MYSQL_TYPE_TIMESTAMP`

Stored as a 4 byte UNIX timestamp (number of seconds since 00:00, Jan 1 1970 UTC).

## Example From mysqlbinlog Utility, CRC32

```
# at 1680
#180611  9:50:51 server id 1  end_log_pos 1754 CRC32 0x5415a8fb 	Write_rows: table id 23 flags: STMT_END_F

BINLOG '
2ykeWxMBAAAAPgAAAJAGAAAAABcAAAAAAAEABHRlc3QACWJ1bGtfbnVsbAAFDwMFE/YGFAAIAAMB
H1bULg8=
2ykeWxcBAAAASgAAANoGAAAAABcAAAAAAAEABf/gATMDAAAAAAAAAAAACECAAACDAP/gATMDAAAA
AAAAAAAACECAAACDAPuoFVQ=
'/*!*/;
```

## Example Event as Written to the Binlog File

```
db 29 1e 5b 17 01 00 00 00 4a 00       .).[.....J.
00 00 da 06 00 00 00 00 17 00 00 00 00 00 01 00  ................
05 ff e0 01 33 03 00 00 00 00 00 00 00 00 00 08  ....3...........
40 80 00 00 83 00 ff e0 01 33 03 00 00 00 00 00  @........3......
00 00 00 00 08 40 80 00 00 83 00 fb a8 15 54     .....@........T                                   ....
```

<sub>_This page is licensed: CC BY-SA / Gnu FDL_</sub>

{% @marketo/form formId="4316" %}
