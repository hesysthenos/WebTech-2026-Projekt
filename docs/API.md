# REST API

How the frontend and backend talk to each other. Agree on changes with the team and update this file first.

## Basics

- Base URL: `http://localhost:3000/api`
- All data is JSON, file uploads use `multipart/form-data`.
- Field names match the database columns, e.g. `created_at`.
- After login, send the token with every request: `Authorization: Bearer <token>`
- The token contains `user_id`, `tenant_id` and `role`. The backend never takes these from the request body.
- Users only access data of their own tenant. IDs in the request body must belong to that tenant too.
- `password_hash` and `stored_name` are never returned.
- An empty list is not an error: `200` with `[]`.

Success codes: `200` for reading and updating, `201` with the new record for creating, `204` without a body for deleting.

## Errors

Every error has the same format:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Please check your input.",
    "fields": { "email": "Invalid email address." }
  }
}
```

`message` can be shown to the user. `fields` only exists for `VALIDATION_ERROR`.

| Status | Code                    | Meaning                                       |
| ------ | ----------------------- | --------------------------------------------- |
| 400    | `VALIDATION_ERROR`      | Input is missing or invalid                   |
| 401    | `UNAUTHORIZED`          | Not logged in, token expired or login failed  |
| 403    | `FORBIDDEN`             | Role is not allowed to do this                |
| 404    | `NOT_FOUND`             | Does not exist or belongs to another tenant   |
| 409    | `CONFLICT`              | Email already taken or record is still in use |
| 409    | `INVALID_TRANSITION`    | Ticket status change is not allowed           |
| 413    | `FILE_TOO_LARGE`        | File is too large                             |
| 415    | `UNSUPPORTED_FILE_TYPE` | File type is not allowed                      |
| 500    | `INTERNAL_ERROR`        | Unexpected error, details only in server log  |

## Routes

**Public** works without a token, **All** means every logged-in user.

### Auth and profile

| Method | Route                   | Role   | Purpose                                       |
| ------ | ----------------------- | ------ | --------------------------------------------- |
| GET    | `/tenants`              | Public | Locations for the sign-up form                |
| POST   | `/auth/register`        | Public | Create an account, role is always `CLIENT`    |
| POST   | `/auth/login`           | Public | Returns `{ "token": "...", "user": { ... } }` |
| POST   | `/auth/forgot-password` | Public | Request a reset link, always returns `200`    |
| POST   | `/auth/reset-password`  | Public | Set a new password with the reset token       |
| GET    | `/profile`              | All    | Own data                                      |
| PATCH  | `/profile`              | All    | Update own data                               |
| PUT    | `/profile/password`     | All    | Change password, the old one is checked       |

### Users

| Method | Route        | Role    | Purpose                                         |
| ------ | ------------ | ------- | ----------------------------------------------- |
| GET    | `/users`     | Manager | List, filter: `role`                            |
| GET    | `/users/:id` | Manager | Single user                                     |
| POST   | `/users`     | Manager | Create a user with any role                     |
| PATCH  | `/users/:id` | Manager | Update data, role or `is_active`                |
| DELETE | `/users/:id` | Manager | Deactivates the account so old tickets are kept |

### Categories and services

| Method | Route               | Role    | Purpose                                                                                   |
| ------ | ------------------- | ------- | ----------------------------------------------------------------------------------------- |
| GET    | `/categories`       | All     | List, sorted by `sort_order`                                                              |
| POST   | `/categories`       | Manager | Create                                                                                    |
| PATCH  | `/categories/:id`   | Manager | Update                                                                                    |
| DELETE | `/categories/:id`   | Manager | Delete, `409` if it still has services                                                    |
| PUT    | `/categories/order` | Manager | Save the order: `{ "ids": [3, 1, 2] }`                                                    |
| GET    | `/services`         | All     | List, filters: `search`, `category_id`, `area`, `max_price`, `min_rating`, `is_available` |
| GET    | `/services/:id`     | All     | Details with average rating and recent reviews                                            |
| POST   | `/services`         | Manager | Create                                                                                    |
| PATCH  | `/services/:id`     | Manager | Update, including `is_available` and `is_visible`                                         |
| DELETE | `/services/:id`     | Manager | Delete, `409` if it has tickets                                                           |
| PUT    | `/services/order`   | Manager | Save the order: `{ "ids": [5, 4] }`                                                       |

Only managers see services with `is_visible = false`. In Express, define the `/order` routes before `/:id`.

### Tickets

| Method | Route                           | Role                           | Purpose                                                   |
| ------ | ------------------------------- | ------------------------------ | --------------------------------------------------------- |
| GET    | `/tickets`                      | Client, Manager, Service Owner | List, filters: `status`, `priority`, `service_id`, `area` |
| GET    | `/tickets/:id`                  | Client, Manager, Service Owner | Single ticket with `allowed_actions`                      |
| POST   | `/tickets`                      | Client, Manager                | Create, only managers can set `client_id`                 |
| PATCH  | `/tickets/:id`                  | Manager, Service Owner         | Update title, description or priority                     |
| DELETE | `/tickets/:id`                  | Manager                        | Delete                                                    |
| POST   | `/tickets/:id/actions`          | Client, Manager, Service Owner | Change the status                                         |
| GET    | `/tickets/:id/history`          | Client, Manager, Service Owner | Status history                                            |
| GET    | `/tickets/:id/work-logs`        | Manager, Service Owner         | Work logs, hidden from clients                            |
| POST   | `/tickets/:id/work-logs`        | Service Owner                  | Create                                                    |
| PATCH  | `/tickets/:id/work-logs/:logId` | Service Owner                  | Update own entry                                          |
| DELETE | `/tickets/:id/work-logs/:logId` | Service Owner                  | Delete own entry                                          |
| GET    | `/ticket-statuses`              | All                            | The six statuses with display names                       |

Clients see their own tickets, service owners the tickets assigned to them, managers all tickets of their tenant.

### Ticket actions

Request body: `{ "action": "resolve", "resolution_summary": "..." }`

| Action     | From                  | To          | Role          | Required field       |
| ---------- | --------------------- | ----------- | ------------- | -------------------- |
| `assign`   | NEW                   | ASSIGNED    | Manager       | `owner_id`           |
| `reject`   | NEW                   | CLOSED      | Manager       | `reason`             |
| `cancel`   | NEW                   | CLOSED      | Client        | `reason`             |
| `start`    | ASSIGNED              | IN_PROGRESS | Service Owner |                      |
| `unclaim`  | ASSIGNED              | NEW         | Service Owner | `reason`             |
| `unassign` | ASSIGNED              | NEW         | Manager       |                      |
| `reassign` | ASSIGNED              | ASSIGNED    | Manager       | `owner_id`           |
| `pause`    | ASSIGNED, IN_PROGRESS | ON_HOLD     | Service Owner | `reason`             |
| `resume`   | ON_HOLD               | IN_PROGRESS | Service Owner |                      |
| `resolve`  | IN_PROGRESS           | RESOLVED    | Service Owner | `resolution_summary` |
| `escalate` | IN_PROGRESS           | ASSIGNED    | Service Owner | `reason`             |
| `close`    | ASSIGNED, IN_PROGRESS | CLOSED      | Manager       | `reason`             |
| `close`    | ON_HOLD               | CLOSED      | Service Owner | `reason`             |
| `close`    | RESOLVED              | CLOSED      | Client        |                      |
| `reopen`   | RESOLVED              | IN_PROGRESS | Client        | `reason`             |

- Anything else returns `409` with `INVALID_TRANSITION`.
- For internal tickets without a client, the manager can `close` and `reopen`.
- Every action adds a row to `ticket_history` in the same transaction and sets `updated_at`.
- `unclaim` and `unassign` clear `owner_id`. `resolve` sets `resolved_at`, `reopen` clears it.
- The frontend only shows the actions in `allowed_actions` and has no hardcoded statuses.

### Ticket chat

| Method | Route                   | Role                           | Purpose                   |
| ------ | ----------------------- | ------------------------------ | ------------------------- |
| GET    | `/tickets/:id/messages` | Client, assigned Service Owner | Messages, oldest first    |
| POST   | `/tickets/:id/messages` | Client, assigned Service Owner | Send: `{ "message": "" }` |

New messages and status changes are also sent live via WebSocket. The server checks the JWT when the connection opens.

### Ratings

| Method | Route                   | Role   | Purpose                                   |
| ------ | ----------------------- | ------ | ----------------------------------------- |
| GET    | `/services/:id/ratings` | All    | Ratings of a service                      |
| POST   | `/tickets/:id/rating`   | Client | Rate an own ticket with status `RESOLVED` |
| PATCH  | `/tickets/:id/rating`   | Client | Update own rating                         |
| DELETE | `/tickets/:id/rating`   | Client | Delete own rating                         |

### Files

| Method | Route                       | Role                           | Purpose                          |
| ------ | --------------------------- | ------------------------------ | -------------------------------- |
| GET    | `/tickets/:id/attachments`  | Client, Manager, Service Owner | List                             |
| POST   | `/tickets/:id/attachments`  | Client, Manager, Service Owner | Upload a file, form field `file` |
| GET    | `/services/:id/attachments` | All                            | Image and documents of a service |
| POST   | `/services/:id/attachments` | Manager                        | Upload a file, form field `file` |
| PUT    | `/profile/avatar`           | All                            | Upload or replace own avatar     |
| GET    | `/attachments/:id`          | Anyone who can see the parent  | Download a file                  |
| PUT    | `/attachments/:id`          | Uploader, Manager              | Replace a file                   |
| DELETE | `/attachments/:id`          | Uploader, Manager              | Delete a file                    |

### Forum

| Method | Route                      | Role            | Purpose                                  |
| ------ | -------------------------- | --------------- | ---------------------------------------- |
| GET    | `/forum/threads`           | All             | List, pinned first, filter: `service_id` |
| GET    | `/forum/threads/:id`       | All             | One thread with its posts                |
| POST   | `/forum/threads`           | Client, Manager | Create                                   |
| PATCH  | `/forum/threads/:id`       | Manager         | Set `is_pinned` or `is_locked`           |
| DELETE | `/forum/threads/:id`       | Manager         | Delete with all posts                    |
| POST   | `/forum/threads/:id/posts` | All             | Reply, `409` if the thread is locked     |
| PATCH  | `/forum/posts/:id`         | Manager         | Set `is_official_answer`                 |
| DELETE | `/forum/posts/:id`         | Manager         | Delete                                   |

### Reports and dashboard

| Method | Route               | Role                   | Purpose                                                       |
| ------ | ------------------- | ---------------------- | ------------------------------------------------------------- |
| GET    | `/reports/data`     | Accountant             | Run: `metric`, `date_from`, `date_to`, `service_id`, `status` |
| GET    | `/reports/data.csv` | Accountant             | Same data as CSV                                              |
| GET    | `/reports`          | Accountant, Manager    | Own reports, managers get the shared ones                     |
| GET    | `/reports/:id`      | Accountant, Manager    | Saved report with its result                                  |
| POST   | `/reports`          | Accountant             | Save                                                          |
| PATCH  | `/reports/:id`      | Accountant             | Update, including `is_shared`                                 |
| DELETE | `/reports/:id`      | Accountant             | Delete                                                        |
| GET    | `/dashboard`        | Manager, Service Owner | Key figures for the role                                      |

Values for `metric`: `TICKETS_PER_DAY`, `TICKETS_PER_WEEK`, `TICKETS_PER_MONTH`, `TOP_SERVICES`, `RESOLUTION_TIME_BY_SERVICE`, `RESOLUTION_TIME_BY_OWNER`, `OWNER_WORKLOAD`.

### Notifications

| Method | Route                | Role | Purpose           |
| ------ | -------------------- | ---- | ----------------- |
| GET    | `/notifications`     | All  | Own, newest first |
| PATCH  | `/notifications/:id` | All  | Mark as read      |

### Emails

| Method | Route            | Role    | Purpose                                               |
| ------ | ---------------- | ------- | ----------------------------------------------------- |
| POST   | `/announcements` | Manager | Send a bulk email: `{ "subject": "", "message": "" }` |

- Bulk emails skip users with `email_opt_out = true`. Users change this via `PATCH /profile`.
- `appointment_at` is set via `PATCH /tickets/:id`.
