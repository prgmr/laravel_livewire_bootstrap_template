# Laravel Livewire Bootstrap Template - Agent Instructions

Laravel 12 + Livewire 4 + Bootstrap 5 project with Docker environment.

## Build Commands

### Docker
```bash
make 03-build  # Build images
make 04-up     # Start containers
make 05-down   # Stop containers
make 05-shell  # Enter container
make logs      # View logs
```

### Laravel/Composer
```bash
cd src && php artisan <command>
make artisan cmd="migrate"
make composer cmd="require package/name"
```

### Frontend (NPM/Vite)
```bash
cd src && npm install
cd src && npm run dev      # Development with hot reload
cd src && npm run build    # Production build
make npm cmd="run dev"
```

### Database
```bash
make migrate                      # Run migrations
make fresh                        # Fresh migration with seeding
```

## Testing Commands

```bash
# Run all tests
cd src && vendor/bin/phpunit
cd src && php artisan test
make test

# Run single test file
cd src && vendor/bin/phpunit tests/Feature/HomeTest.php

# Run single test method
cd src && vendor/bin/phpunit --filter test_example tests/Feature/HomeTest.php
cd src && php artisan test --filter test_example
```

Test suites: `tests/Unit`, `tests/Feature`

## Code Style Guidelines

### PHP (Laravel Standards)

**Formatting**: Use Laravel Pint
```bash
cd src && vendor/bin/pint
cd src && vendor/bin/pint --test  # Check only
```

**Structure**:
- PSR-4 autoloading, namespaces: `App\`
- Classes: PascalCase (`UserController`)
- Methods: camelCase (`getUserData`)
- Variables: camelCase (`$userId`)

**Imports**: One `use` per line, sorted alphabetically, external first then internal
```php
namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\User;
```

**Type Declarations**: PHP 8.2+ type hints required for all methods, use `void` for no return
```php
public function index(): array { return $this->data; }
public function process(): void { /* logic */ }
```

**Class Properties**: Public for Livewire components, protected for model attributes
```php
protected $fillable = ['name', 'email'];
/** @var array<string, mixed> */
public array $items = [];
```

**Naming Conventions**:
- Tables: snake_case (`user_profiles`)
- Relationships: camelCase (`user()`, `comments()`)
- Routes: lowercase with dots (`users.index`)
- Env vars: UPPER_SNAKE_CASE (`APP_ENV`)

**Livewire Components**: Create via `php artisan make:livewire ComponentName`, classes in `app/Livewire/`, views in `resources/views/livewire/`, use SFC (Single File Components) by default

**Error Handling**: Use Laravel's exception handling, validate requests in controllers, return proper HTTP status codes

### JavaScript

- ES6+ syntax, semicolons required, double quotes
```javascript
import axios from "axios";
export function fetchData() { return axios.get("/api/data"); }
```

### Blade Templates

- `@extends('layouts.app')` for layout
- `@section('content')` / `@endsection`
- `@livewire('component-name')` for components
- `@csrf`, `@auth`, `@guest`, `{{ }}` for escaped output
- `{!! !!}` for unescaped (use carefully)

### SCSS/CSS

- Location: `resources/sass/`
- Import Bootstrap: `@import 'bootstrap/scss/bootstrap';`
- Variables in `_variables.scss`
- Use Bootstrap classes, custom SCSS for overrides

## Development Workflow

1. Make code changes
2. Format PHP: `cd src && vendor/bin/pint`
3. Run tests: `cd src && vendor/bin/phpunit`
4. For frontend: `cd src && npm run dev`
5. Commit changes

## Important Notes

- Laravel Sail for Docker environment
- Livewire v4 supports SFC by default
- Bootstrap 5 UI framework, Vite for bundling
- Migrations/seeders in `database/`
- Routes in `routes/web.php`, config in `config/`
- All commands from `src/` directory or via Docker

## Common Tasks

```bash
cd src && php artisan make:livewire ComponentName
cd src && php artisan make:controller ControllerName
cd src && php artisan make:migration create_table_name
cd src && php artisan cache:clear config:clear route:clear view:clear
```
