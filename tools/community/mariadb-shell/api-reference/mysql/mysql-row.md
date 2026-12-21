---
description: >-
  Represents a Row in a Result.
---

# mysql.Row

When a row object is created, its fields are exposed as properties of the Row object if two conditions are met:

* Its name must be a valid identifier: \[\_a-zA-Z\]\[\_a-zA-Z0-9\]\*
* Its name must be different from names of the members of this object.

In the case a field does not met these conditions, it must be retrieved through the Row.get\_field(&lt;field\_name&gt;) function.

## Properties

| Property | Description |
| --- | --- |
| `length` | Returns number of fields in the Row. |

## Functions

| Function | Description |
| --- | --- |
| [`get_field()`](#get_field) | Returns the value of the field named `name`. |
| [`get_length()`](#get_length) | Returns number of fields in the Row. |

## get_field()

Returns the value of the field named `name`.

```python
<Row>.get_field(name)
```

| Parameter | Description |
| --- | --- |
| `name` | The name of the field to be retrieved. |

## get_length()

Returns number of fields in the Row.

```python
<Row>.get_length()
```
