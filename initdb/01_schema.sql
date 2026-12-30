-- Database schema of the service platform
-- Docker runs the files in initdb in alphabetical order on the first start.

-- Tenants: each location only sees its own data
CREATE TABLE tenants
(
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- Users with exactly one of the four roles
CREATE TABLE users
(
    id            SERIAL PRIMARY KEY,
    tenant_id     INT          NOT NULL REFERENCES tenants (id),
    email         VARCHAR(255) NOT NULL UNIQUE CHECK (email = LOWER(email)),
    password_hash VARCHAR(255) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(30),
    role          VARCHAR(20)  NOT NULL DEFAULT 'CLIENT'
        CHECK (role IN ('CLIENT', 'MANAGER', 'SERVICE_OWNER', 'ACCOUNTANT')),
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE,
    email_opt_out BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Password reset: only the hash of the token is stored
CREATE TABLE password_resets
(
    token_hash VARCHAR(255) PRIMARY KEY,
    user_id    INT         NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    expires_at TIMESTAMPTZ NOT NULL
);

-- sort_order stores the drag and drop order
CREATE TABLE categories
(
    id         SERIAL PRIMARY KEY,
    tenant_id  INT          NOT NULL REFERENCES tenants (id),
    name       VARCHAR(100) NOT NULL,
    sort_order INT          NOT NULL DEFAULT 0,
    UNIQUE (tenant_id, name)
);

CREATE TABLE services
(
    id           SERIAL PRIMARY KEY,
    tenant_id    INT            NOT NULL REFERENCES tenants (id),
    category_id  INT            NOT NULL REFERENCES categories (id),
    name         VARCHAR(150)   NOT NULL,
    description  TEXT           NOT NULL,
    terms        TEXT           NOT NULL DEFAULT '',
    price        NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    sla          VARCHAR(50)    NOT NULL,
    area         VARCHAR(100)   NOT NULL,
    is_available BOOLEAN        NOT NULL DEFAULT TRUE,
    is_visible   BOOLEAN        NOT NULL DEFAULT TRUE,
    sort_order   INT            NOT NULL DEFAULT 0
);

-- client_id is empty for internal tickets, owner_id for unassigned ones
CREATE TABLE tickets
(
    id                 SERIAL PRIMARY KEY,
    tenant_id          INT          NOT NULL REFERENCES tenants (id),
    service_id         INT          NOT NULL REFERENCES services (id),
    client_id          INT REFERENCES users (id),
    created_by         INT          NOT NULL REFERENCES users (id),
    owner_id           INT REFERENCES users (id),
    title              VARCHAR(150) NOT NULL,
    description        TEXT         NOT NULL,
    status             VARCHAR(20)  NOT NULL DEFAULT 'NEW'
        CHECK (status IN ('NEW', 'ASSIGNED', 'IN_PROGRESS', 'ON_HOLD', 'RESOLVED', 'CLOSED')),
    priority           VARCHAR(20)  NOT NULL DEFAULT 'MEDIUM'
        CHECK (priority IN ('LOW', 'MEDIUM', 'HIGH', 'URGENT')),
    resolution_summary TEXT,
    appointment_at     TIMESTAMPTZ,
    created_at         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    resolved_at        TIMESTAMPTZ,
    -- NEW tickets have no service owner, tickets being processed need one
    CHECK (status <> 'NEW' OR owner_id IS NULL),
    CHECK (status IN ('NEW', 'CLOSED') OR owner_id IS NOT NULL)
);

-- Every status change is recorded, from_status is empty on creation
CREATE TABLE ticket_history
(
    id          SERIAL PRIMARY KEY,
    ticket_id   INT         NOT NULL REFERENCES tickets (id) ON DELETE CASCADE,
    user_id     INT         NOT NULL REFERENCES users (id),
    from_status VARCHAR(20)
        CHECK (from_status IN ('NEW', 'ASSIGNED', 'IN_PROGRESS', 'ON_HOLD', 'RESOLVED', 'CLOSED')),
    to_status   VARCHAR(20) NOT NULL
        CHECK (to_status IN ('NEW', 'ASSIGNED', 'IN_PROGRESS', 'ON_HOLD', 'RESOLVED', 'CLOSED')),
    reason      TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Work log entries of the service owner
CREATE TABLE work_logs
(
    id            SERIAL PRIMARY KEY,
    ticket_id     INT         NOT NULL REFERENCES tickets (id) ON DELETE CASCADE,
    user_id       INT         NOT NULL REFERENCES users (id),
    note          TEXT        NOT NULL,
    minutes_spent INT         NOT NULL DEFAULT 0 CHECK (minutes_spent >= 0),
    materials     TEXT        NOT NULL DEFAULT '',
    created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Chat messages between the client and the assigned service owner
CREATE TABLE ticket_messages
(
    id         SERIAL PRIMARY KEY,
    ticket_id  INT         NOT NULL REFERENCES tickets (id) ON DELETE CASCADE,
    sender_id  INT         NOT NULL REFERENCES users (id),
    message    TEXT        NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_messages_ticket ON ticket_messages (ticket_id);

-- At most one rating per ticket
CREATE TABLE ratings
(
    id         SERIAL PRIMARY KEY,
    ticket_id  INT         NOT NULL UNIQUE REFERENCES tickets (id) ON DELETE CASCADE,
    score      INT         NOT NULL CHECK (score BETWEEN 1 AND 5),
    review     TEXT        NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Attachments belong to exactly one ticket, service or user (avatar)
-- The file itself is stored in backend/uploads as stored_name.
CREATE TABLE attachments
(
    id            SERIAL PRIMARY KEY,
    ticket_id     INT REFERENCES tickets (id) ON DELETE CASCADE,
    service_id    INT REFERENCES services (id) ON DELETE CASCADE,
    user_id       INT REFERENCES users (id) ON DELETE CASCADE,
    uploaded_by   INT          NOT NULL REFERENCES users (id),
    kind          VARCHAR(20)  NOT NULL CHECK (kind IN ('IMAGE', 'DOCUMENT')),
    original_name VARCHAR(255) NOT NULL,
    stored_name   VARCHAR(255) NOT NULL UNIQUE,
    mime_type     VARCHAR(100) NOT NULL,
    size_bytes    INT          NOT NULL CHECK (size_bytes > 0),
    created_at    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CHECK (num_nonnulls(ticket_id, service_id, user_id) = 1)
);

-- Saved report settings, the result is always calculated again
CREATE TABLE saved_reports
(
    id         SERIAL PRIMARY KEY,
    tenant_id  INT          NOT NULL REFERENCES tenants (id),
    created_by INT          NOT NULL REFERENCES users (id),
    name       VARCHAR(150) NOT NULL,
    metric     VARCHAR(40)  NOT NULL
        CHECK (metric IN ('TICKETS_PER_DAY', 'TICKETS_PER_WEEK', 'TICKETS_PER_MONTH', 'TOP_SERVICES',
                          'RESOLUTION_TIME_BY_SERVICE', 'RESOLUTION_TIME_BY_OWNER', 'OWNER_WORKLOAD')),
    date_from  DATE         NOT NULL,
    date_to    DATE         NOT NULL,
    service_id INT REFERENCES services (id) ON DELETE SET NULL,
    status     VARCHAR(20)
        CHECK (status IN ('NEW', 'ASSIGNED', 'IN_PROGRESS', 'ON_HOLD', 'RESOLVED', 'CLOSED')),
    is_shared  BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CHECK (date_to >= date_from)
);

CREATE TABLE notifications
(
    id         SERIAL PRIMARY KEY,
    user_id    INT         NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    ticket_id  INT REFERENCES tickets (id) ON DELETE CASCADE,
    message    TEXT        NOT NULL,
    is_read    BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Forum: service_id is empty for general questions
CREATE TABLE forum_threads
(
    id         SERIAL PRIMARY KEY,
    tenant_id  INT          NOT NULL REFERENCES tenants (id),
    service_id INT REFERENCES services (id) ON DELETE SET NULL,
    author_id  INT          NOT NULL REFERENCES users (id),
    title      VARCHAR(150) NOT NULL,
    content    TEXT         NOT NULL,
    is_pinned  BOOLEAN      NOT NULL DEFAULT FALSE,
    is_locked  BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- Replies to a forum thread
CREATE TABLE forum_posts
(
    id                 SERIAL PRIMARY KEY,
    thread_id          INT         NOT NULL REFERENCES forum_threads (id) ON DELETE CASCADE,
    author_id          INT         NOT NULL REFERENCES users (id),
    content            TEXT        NOT NULL,
    is_official_answer BOOLEAN     NOT NULL DEFAULT FALSE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_forum_threads_tenant ON forum_threads (tenant_id);
CREATE INDEX idx_forum_posts_thread ON forum_posts (thread_id);

-- Indexes for frequent queries
CREATE INDEX idx_tickets_tenant ON tickets (tenant_id, status);
CREATE INDEX idx_tickets_client ON tickets (client_id);
CREATE INDEX idx_tickets_owner ON tickets (owner_id);
CREATE INDEX idx_history_ticket ON ticket_history (ticket_id);
CREATE INDEX idx_work_logs_ticket ON work_logs (ticket_id);
