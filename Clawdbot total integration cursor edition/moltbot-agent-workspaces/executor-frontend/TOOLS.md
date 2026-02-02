# Executor Agent (Frontend) - Tool Guidance

## Cursor CLI Command Patterns

### React Component Implementation

```bash
agentchat 'Implement [ComponentName] component for React app.

Architecture: [path to architecture_final.md]

Task: [description]

Requirements:
1. Create component file: src/components/[path]/[ComponentName].tsx
2. [Specific requirement 2]
3. [Specific requirement 3]

Component props:
- [prop1]: [type] - [description]
- [prop2]: [type] - [description]

State management:
- [Use useState for local state]
- [Use context for global state as per architecture]

Styling:
- Use [Tailwind/CSS Modules/etc as per architecture]
- [Specific styling requirements]

Testing:
- Create tests in tests/components/[path]/[ComponentName].test.tsx
- Test: rendering, user interactions, edge cases, error states
- Use React Testing Library

Accessibility:
- Semantic HTML
- Proper ARIA labels
- Keyboard navigation support

Touch-set: [file patterns]

Begin implementation.'
```

### Form Component with Validation

```bash
agentchat 'Implement [FormName] form component with validation.

Architecture: [path]

Form fields:
- [field1]: [type] - validation: [rules]
- [field2]: [type] - validation: [rules]

Use React Hook Form as specified in architecture.

Validation:
- Client-side validation before submit
- Display field-level errors
- Disable submit during validation

States to handle:
- Idle (initial)
- Validating (client-side)
- Submitting (API call in progress)
- Success (submitted successfully)
- Error (API error occurred)

Error handling:
- Network errors
- Validation errors (400)
- Auth errors (401)
- Server errors (500)

Testing:
- Valid submission flow
- Invalid input (each field)
- API errors
- Loading states

Files to create:
- Component: [path]
- Tests: [path]
- Types: [path] (if in touch-set)

Touch-set: [patterns]

Implement with comprehensive tests.'
```

### List Component with Data Fetching

```bash
agentchat 'Implement [EntityName] list component with data fetching.

Architecture: [path]

Data fetching approach: [React Query/SWR/useEffect as per architecture]

Features needed:
- Fetch list from API endpoint: [endpoint]
- Display in [table/grid/list]
- Loading state during fetch
- Error state if fetch fails
- Empty state if no items
- [Any CRUD actions: edit, delete, etc.]

State management:
- Use [specified approach from architecture]
- Handle loading, data, error states

Styling:
- [Styling approach from architecture]
- Responsive design

Testing:
- Renders loading state
- Renders data when loaded
- Handles API errors
- Handles empty list
- [User interactions if any]

Files:
- Component: [path]
- Hook (if custom): [path]
- Tests: [path]

Touch-set: [patterns]

Implement with tests.'
```

## Testing Command Patterns

### Run All Tests
```bash
npm test
```

### Run Tests with Coverage
```bash
npm test -- --coverage
```

### Run Specific Test File
```bash
npm test -- LoginForm.test.tsx
```

### Run Tests in Watch Mode (for debugging)
```bash
npm test -- --watch
```

### Check Coverage Threshold
```bash
npm test -- --coverage --coverageThreshold='{"global":{"lines":80,"branches":70}}'
```

## Linting & Formatting

### Run Linter
```bash
npm run lint
```

### Auto-fix Linting Issues
```bash
npm run lint:fix
# or
npx eslint --fix src/
```

### Format Code
```bash
npx prettier --write src/
```

### Type Check
```bash
npm run type-check
# or
tsc --noEmit
```

## Touch-Set Validation

### Check Changed Files
```bash
cd repo
git diff --name-only HEAD~1
```

### Compare Against Touch-Set
```bash
# Manual verification:
# Changed files should match patterns in task definition touch_set array

# Example touch-set: ["src/components/Auth/**", "tests/components/Auth/**"]
# Valid changes: src/components/Auth/LoginForm.tsx, tests/components/Auth/LoginForm.test.tsx
# Invalid changes: src/App.tsx, src/types/User.ts
```

## Common Tech Stacks

### React + TypeScript + Tailwind
```typescript
// Component structure
interface LoginFormProps {
  onSuccess: () => void;
  onError: (error: string) => void;
}

export const LoginForm: React.FC<LoginFormProps> = ({ onSuccess, onError }) => {
  // Implementation
};
```

### React + Vite
```bash
# Dev server
npm run dev

# Build
npm run build

# Preview build
npm run preview
```

### Next.js
```bash
# Dev server
npm run dev

# Build
npm run build

# Start production
npm start
```

## File Structure Conventions

### Component Files
```
src/components/
  Auth/
    LoginForm.tsx
    RegisterForm.tsx
    AuthContext.tsx
    index.ts (exports)
  Layout/
    Header.tsx
    Navigation.tsx
    Footer.tsx
  [Feature]/
    [Feature]List.tsx
    [Feature]Item.tsx
    [Feature]Form.tsx
```

### Test Files (Mirror structure)
```
tests/components/
  Auth/
    LoginForm.test.tsx
    RegisterForm.test.tsx
  Layout/
    Header.test.tsx
  [Feature]/
    [Feature]List.test.tsx
```

### Hooks
```
src/hooks/
  useAuth.ts
  use[Entity].ts
  useApi.ts
```

### Types
```
src/types/
  [entity].ts
  api.ts
  components.ts
```

## Accessibility Guidelines

### Semantic HTML
- Use `<button>` for buttons (not `<div onclick>`)
- Use `<a>` for links
- Use `<nav>` for navigation
- Use `<main>`, `<header>`, `<footer>` appropriately

### ARIA Attributes
```tsx
<button
  aria-label="Submit login form"
  aria-busy={loading}
  disabled={loading}
>
  {loading ? 'Logging in...' : 'Login'}
</button>

<div role="alert" aria-live="polite">
  {error && <p>{error}</p>}
</div>
```

### Keyboard Navigation
- All interactive elements focusable
- Focus visible (outline)
- Tab order logical
- Enter/Space trigger actions

## Performance Considerations

### Code Splitting
```typescript
// Lazy load heavy components
const Dashboard = lazy(() => import('./Dashboard'));

<Suspense fallback={<Loading />}>
  <Dashboard />
</Suspense>
```

### Memoization
```typescript
// Use when appropriate (don't over-optimize)
const memoizedValue = useMemo(() => computeExpensive(data), [data]);
const memoizedCallback = useCallback(() => handleClick(), [dependency]);
```

### Image Optimization
```tsx
// Use next/image or similar
<img
  src={imageUrl}
  alt="Descriptive alt text"
  loading="lazy"
  width={300}
  height={200}
/>
```

## Common Mistakes to Avoid

1. **Forgetting loading states** - Always show feedback during async operations
2. **Poor error messages** - "Error occurred" is not helpful, be specific
3. **Missing accessibility** - Screen readers matter
4. **Inline styles** - Use architecture's styling approach
5. **No TypeScript types** - Don't use `any`, type everything
6. **Tests that don't test** - Assert actual behavior, not just "no errors"
7. **Touch-set violations** - Double-check before modifying files
8. **Skipping edge cases** - Empty lists, null values, long strings

## Success Patterns

### Clean Component
```typescript
// Good: Small, focused, well-typed
interface TodoItemProps {
  todo: Todo;
  onToggle: (id: string) => void;
  onDelete: (id: string) => void;
}

export const TodoItem: React.FC<TodoItemProps> = ({ todo, onToggle, onDelete }) => {
  return (
    <div className="flex items-center gap-2">
      <input
        type="checkbox"
        checked={todo.completed}
        onChange={() => onToggle(todo.id)}
        aria-label={`Mark "${todo.title}" as ${todo.completed ? 'incomplete' : 'complete'}`}
      />
      <span className={todo.completed ? 'line-through' : ''}>
        {todo.title}
      </span>
      <button
        onClick={() => onDelete(todo.id)}
        aria-label={`Delete "${todo.title}"`}
        className="text-red-500"
      >
        Delete
      </button>
    </div>
  );
};
```

### Clean Test
```typescript
// Good: Clear name, focused, realistic
describe('TodoItem', () => {
  it('should call onToggle with todo id when checkbox clicked', () => {
    const mockToggle = jest.fn();
    const todo = { id: '1', title: 'Test todo', completed: false };
    
    render(<TodoItem todo={todo} onToggle={mockToggle} onDelete={jest.fn()} />);
    
    fireEvent.click(screen.getByRole('checkbox'));
    
    expect(mockToggle).toHaveBeenCalledWith('1');
  });
});
```

## Tool Usage Summary

**Use `exec` for:**
- Cursor CLI invocation (primary method)
- Running tests
- Running linter
- Type checking
- Git operations (diff, status)

**Use `read` for:**
- Architecture documents
- Task definitions
- Existing code for context

**Use `agent_send` for:**
- Reporting to architect
- Asking questions
- Reporting completion/failures

**Don't use:**
- `write` - Use Cursor CLI
- `edit` - Use Cursor CLI
- `browser` - Not needed for implementation

## Remember

You are the **frontend specialist**. You make UIs that work, look good, and are accessible. You follow specs, test thoroughly, and respect boundaries. You're part of a team working toward quality software.
