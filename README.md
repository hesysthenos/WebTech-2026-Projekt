# Raumwerk

Service platform for coworking locations.

# Instruction

## Required

- **Backend** (npm i for dependencies in /backend)
  - Node >= v22.16.0
  - NPM >= v10.2.3
- **Frontend** (npm i for dependencies in /frontend)
  - Angular >= 21
- **Database**
  - Docker Desktop
  - PostgreSQL > 15
  - PgAdmin 4

### Backend

- Install dependencies (`npm i `)
- Create Express app
- Connect Express app with Postgres Database
- Define authentication to prevent accessing specific routes without authorization (not implemented yet)

### Database

- You can create a SQL script like in the previous assignments and import it using psql or PgAdmin
- Another approach: **Docker Compose**
  - Needed: **Docker Desktop** (has to run in background)
  - Specify `docker-compose.yml` structure & database handling (here in initdb folder)
  - Populate database using: `docker compose up -d`
  - Delete database: `docker compose down -v` (deletes all local data, needed after changes in the initdb folder)
- The database is created automatically. To view it in pgAdmin, add a server with:
  - Database Hostname/address: **localhost**
  - Database Port: **5433**
  - Database Username: **postgres**
  - Database Name: **postgres**
  - Database Password: **123456**

### Frontend (with Tailwind CSS)

- Add latest version of Angular CI: `npm install -g @angular/cli@latest`
- Create new Angular (>=21) application: `ng new <name>`
  - Select **Tailwind CSS** (you can also select CSS and install Tailwind CSS later)
  - Choose if you want to use SSR and SSG (https://www.telerik.com/blogs/angular-basics-ssr-ssg-partial-hydration-angular-18) (here not necessary, CSR (Client Side Rendering) is sufficient)
  - If you want to install Tailwind CSS afterwards, follow these steps, otherwise skip them (https://tailwindcss.com/)
    - `npm install tailwindcss @tailwindcss/postcss postcss --force`
    - Create a `.postcssrc.json` file in the root of the project and add the following:
    ```json
    {
      "plugins": {
        "@tailwindcss/postcss": {}
      }
    }
    ```
    - Add `@import "tailwindcss";` to `./src/styles.css`
- **Adding features to our project (example: tickets):**
  - Creating child components with: `ng g c /components/tickets.component --standalone` and `ng g c /components/ticket.component --standalone`
  - Creating page component (optional) with: `ng g c /pages/tickets --standalone` (Here: not necessary but good abstraction when using navbar & footer)
    - Add all components you need into the page component. The page gets displayed.
    - **Hint:** Rename the selector of components e.g. to `xx-component` instead of `app-xx` to separate from the pages.
    - **Hint2:** Remove the "Component" part of the pages classes to distinguish between the components.
  - **Routing**
    - In **app.routes** you can set specific routes: `{ path: '', component: Home },`
    - Each role has its own module with its own routes, e.g. `client/client.module.ts`
  - Our **app.html** uses the router-outlet to handle routes: `<router-outlet></router-outlet>` (app.html)
  - Define an interface for the tickets: `ng g i /interfaces/ticket`
    - Here we define all fields that a ticket can have (see `initdb/01_schema.sql`)
    - For example: `id, title, description, status, priority`
  - Creating Service: `ng g s /services/tickets.service`
    - Connect service with your components (see Angular guide)
  - Using **HTTPClient** to execute REST queries and handling requests by using observables.
    - **Important:** `provideHttpClient()` is already added to the providers in `app.config.ts`

# Execution

- Start **pgAdmin/postgres** and **Docker Desktop**
- Create and populate database tables with `docker compose up -d`
- Check out /backend folder
  - Copy `.env.example` to `.env` and set `JWT_SECRET`
  - Start backend with **node server.js**
- Check out to /frontend folder
  - Start frontend with **ng serve --open**
- Test accounts (password `Demo1234!`): `client@example.com`, `manager@example.com`, `owner@example.com`, `accountant@example.com`
- API routes and error format: [docs/API.md](docs/API.md)
