# Auth

## Gem

Sorcery core (`gem 'sorcery', '0.18.0'`) — **not** Devise.

## What Sorcery provides

`authenticates_with_sorcery!` in `Core::User` gives the following helpers in controllers and views:

- `current_user` — returns the logged-in `Core::User` or `nil`
- `require_login` — redirects to login if not authenticated
- `auto_login(user)` — logs the user in (used after successful credentials check)
- `logout` — clears the session
- `logged_in?` — boolean

## Core::User

```ruby
class Core::User < ApplicationRecord
  authenticates_with_sorcery!
  enum :scope, { admin: 0, customer: 1, driver: 2 }
end
```

Relevant columns: `email`, `crypted_password`, `salt`, `scope`, `first_name`, `last_name`.

Associations:
- `has_many :tenant_users`
- `has_many :tenants, through: :tenant_users`

Instance method:
- `primary_tenant` — returns `tenants.first`

## Login flow

```
POST /authentication/session
  → Authentication::SessionsController#create
    → Authentication::Login.new(email, password).call
      → Core::User.authenticate(email, password)
        → if valid: auto_login(user) + redirect
        → if invalid: render :new, status: :unprocessable_content
```

## Post-login redirect

```ruby
def after_login_path(user)
  case user.scope.to_sym
  when :admin    then admin_dashboard_index_path
  when :customer then customer_dashboard_index_path
  when :driver   then driver_dashboard_index_path
  end
end
```

## Guards

| Guard | Where | What it does |
|-------|-------|--------------|
| `require_login` | `Admin::BaseController`, `Customer::BaseController`, `Driver::BaseController` | Sorcery built-in — redirects to login |
| `authorize_role!` | `Admin::BaseController` | `head :forbidden` unless `current_user.admin?` |
| `authorize_role!` | `Customer::BaseController` | `head :forbidden` unless `current_user.customer?` |
| `authorize_role!` | `Driver::BaseController` | `head :forbidden` unless `current_user.driver?` |

## Where require_login is skipped

`Authentication::SessionsController` skips it:

```ruby
skip_before_action :require_login, raise: false
```

This is necessary so unauthenticated users can access the login page and submit credentials.

## Mocking auth in specs

### Controller specs

```ruby
let(:user) { instance_double('Core::User', id: 1, admin?: true, customer?: false, driver?: false) }
before { allow(controller).to receive(:current_user).and_return(user) }
```

### System specs

Use the `sign_in` helper defined in `spec/support/authentication.rb`:

```ruby
sign_in user  # uses login form with factory default password "password"
```

## Pending

- Sorcery `brute_force` submodule is not yet activated (TODO in `Authentication::SessionsController`).
