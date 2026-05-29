# Context for AI: phone_numbers field migration

In the admin app, the `phone_numbers` field on the `vendors` table was changed from a single string to a **JSON-encoded array of strings** stored in a `text` column.

## What the database stores

A JSON-encoded string array in a `text` column:
```
'["0912345678", "0987654321"]'
```

## What the customer app needs to do

Update the `Vendor` model to deserialize `phone_numbers` from the database using the following logic — it must handle **3 legacy cases** gracefully:

| Case | Raw value | Handle as |
|---|---|---|
| Normal (new) | `'["0912345678"]'` | `jsonDecode` → `List<String>` |
| Native Postgres array (if Supabase returns a real list) | `["0912345678"]` | Cast directly to `List<String>` |
| Legacy single string | `"0912345678"` | Wrap in a list: `[value]` |
| Null / empty | `null` or `""` | Return `[]` |

## Reference Dart implementation

Replace any existing single-phone-number field with:

```dart
final List<String> phoneNumbers;
```

And deserialize it with:

```dart
phoneNumbers: _parsePhoneNumbers(json['phone_numbers']),
```

```dart
static List<String> _parsePhoneNumbers(dynamic value) {
  if (value == null) return [];
  if (value is List) return value.cast<String>();
  if (value is String && value.isNotEmpty) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) return decoded.cast<String>();
    } catch (_) {
      return [value]; // legacy plain string fallback
    }
  }
  return [];
}
```

## Notes

- The column name in Supabase is `phone_numbers` (snake_case).
- There is no separate `phone`, `phone_one`, `phone_two` etc. — everything is in this single array field.
- Display all numbers by iterating `phoneNumbers` — there is no fixed maximum count.
