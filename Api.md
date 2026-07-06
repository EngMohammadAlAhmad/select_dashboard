# API Reference — Select Dashboard

## Base URL

```
https://select.sy/api
```

All requests are prefixed with `/admin/`.

---

## Authentication

### Headers

All authenticated endpoints require a Bearer token in the `Authorization` header:

```
Authorization: Bearer <token>
Accept-Language: en   (or ar)
```

The token is stored in encrypted secure storage (`flutter_secure_storage`) after login via `CacheHelper.saveAuthToken()` and read by feature datasources through `CacheHelper.getAuthToken()` for `Authorization` headers on each request.

---

## Auth

### Login
```
POST /admin/auth/login
```
**Body:**
```json
{
  "email": "string",
  "password": "string"
}
```
**Response:** `LoginEntity` containing the auth token and user info.

---

### Change Password
```
POST /admin/auth/change-password
```
**Body:**
```json
{
  "oldPassword": "string",
  "newPassword": "string"
}
```

---

## Users

### Get Current User Info
```
GET /admin/auth/me
```

### Add User
```
POST /admin/auth/Add
```
**Params:** `AddUserParams` — name, email, password, role

### Get All Users
```
GET /admin/auth/GetAllUsers
```

---

## Restaurants

### Get All Restaurants
```
GET /admin/restaurants/GetAll
```

### Get Restaurant by ID
```
GET /admin/restaurants/GetById
```
**Query:** `id`

### Create Restaurant
```
POST /admin/restaurants/Create
```

### Update Restaurant
```
PUT /admin/restaurants/Update
```

---

## Tables

### Get Tables by Restaurant
```
GET /admin/restaurantTables/GetTablesByRestaurantId
```
**Params:** `GetTablesParams` — restaurantId, filters

### Add Table
```
POST /admin/restaurantTables/AddTable
```

### Delete Table
```
DELETE /admin/restaurantTables/DeleteTable
```

### Toggle Table Active Status
```
PATCH /admin/restaurantTables/ToggleActive
```

### Reserve Table
```
POST /admin/restaurantTables/ReserveTable
```
**Params:** `AddReservationParams` — tableId, customerName, date, time, partySize

### Get Sections by Restaurant
```
GET /admin/sections/GetAll
```
**Query:** restaurantId

### Add Section
```
POST /admin/sections/AddSection
```

---

## Menu Management — Catalog

### Get All Categories
```
GET /admin/categories/GetAll
```
**Query:** restaurantId

### Add Category
```
POST /admin/categories/AddCategory
```
**Params:** `AddCategoryParams`

### Toggle Category Active
```
PATCH /admin/categories/ToggleActive
```

### Get Items by Category
```
GET /admin/items/GetAll
```
**Query:** categoryId

### Add Item
```
POST /admin/items/Add
```
**Params:** `AddItemsParams`

### Delete Item
```
DELETE /admin/items/Delete
```

### Toggle Item Active
```
PATCH /admin/items/ToggleActive
```

---

## Menu Management — Modifiers

### Get Modifier Groups
```
GET /admin/modifiergroups/GetAll
```

### Add Modifier Group
```
POST /admin/modifiergroups/Add
```
**Params:** `AddModifiersGroupParams`

### Delete Modifier Group
```
DELETE /admin/modifiergroups/Delete
```

### Get Modifiers by Group
```
GET /admin/modifiers/GetAll
```
**Query:** groupId

### Add Modifier
```
POST /admin/modifiers/Add
```
**Params:** `AddModifierParams`

### Toggle Modifier Active
```
PATCH /admin/modifiers/ToggleActive
```

---

## Menu Management — Combos

### Get All Combos
```
GET /admin/combos/GetAll
```
**Query:** restaurantId

### Create / Update Combo
```
POST /admin/combos/Save
```
**Params:** `CreateAndUpdateComboParams` — name, price, image, steps (each step has min/max and a list of items)

### Toggle Combo Active
```
PATCH /admin/combos/ToggleActive
```

### Delete Combo
```
DELETE /admin/combos/Delete
```

---

## Promotions

### Get All Promotions
```
GET /admin/promotions/GetAll
```
**Params:** `PaginationParams` — page, perPage

### Add Promotion
```
POST /admin/promotions/AddCategory
```
**Params:** `AddPromotionParams`

### Toggle Promotion Active
```
PATCH /admin/promotions/ToggleActive
```

### Delete Promotion
```
DELETE /admin/promotions/Delete
```

### Get Promotion Items
```
GET /admin/promotionItems/GetAll
```
**Query:** promotionId

---

## Orders

### Get All Orders
```
GET /admin/orders/GetAll
```
**Params:** `GetOrdersParams` — restaurantId, status, page

### Update Order Status
```
PATCH /admin/orders/updatestatus
```
**Params:** `UpdateOrderStatusParams` — orderId, newStatus

---

## Taxes

### Get All Tax Types
```
GET /admin/taxes/types/GetAll
```

### Create Tax Type
```
POST /admin/taxes/types/Create
```
**Params:** `CreateTaxTypeParams`

### Update Tax Type
```
PUT /admin/taxes/types/Update
```
**Params:** `UpdateTaxTypeParams`

### Delete Tax Type
```
DELETE /admin/taxes/types/Delete
```

### Get All Tax Rules
```
GET /admin/taxes/rules/GetAll
```
**Query:** taxTypeId

### Create Tax Rule
```
POST /admin/taxes/rules/Create
```
**Params:** `CreateTaxRuleParams`

### Update Tax Rule
```
PUT /admin/taxes/rules/Update
```
**Params:** `UpdateTaxRuleParams`

### Delete Tax Rule
```
DELETE /admin/taxes/rules/Delete
```

---

## Error Logs

### Get Error Logs
```
GET /admin/generalAPIs/GetErroeLog
```

---

## Error Handling

All API errors are caught by `DioConsumer` and mapped as follows:

| HTTP Status | Failure Type     | Behavior                                 |
|-------------|------------------|------------------------------------------|
| 400         | `ServerFailure`  | Show error message from response body    |
| 401         | `ServerFailure`  | Clear token, redirect to login           |
| 404         | `ServerFailure`  | Show not found message                   |
| 500         | `ServerFailure`  | Show generic server error                |
| No internet | `NetworkFailure` | Checked via `NetworkInfo` before request |

Errors propagate as `Left<Failure>` through `Either<Failure, T>` all the way to the BLoC, which exposes them via `BaseState.errorMessage`.

---

## Pagination

Paginated endpoints accept `PaginationParams`:
```json
{
  "page": 1,
  "perPage": 10
}
```
