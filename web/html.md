# HTML and CSS Standard

Base: WHATWG HTML Living Standard and the MDN HTML and CSS code style guidelines. Rules below extend or override them. Project rules: [Web](web.md).

## HTML formatting
- 4 spaces. Lowercase element and attribute names. Double-quoted attribute values.
- Boolean attributes without a value: `required`, not `required="required"`.
- No closing slash on void elements: `<input>`, not `<input />`.

## Page skeleton
Every page starts from this:
```html
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login - Product Name</title>
    <link rel="stylesheet" href="/css/vendor/simple.css">
    <link rel="stylesheet" href="/css/app.css">
    <script src="/js/common.js" defer></script>
    <script src="/js/login.js" defer></script>
</head>

<body>
    <main>
    </main>
</body>

</html>
```
- Scripts load in `<head>` with `defer`. No scripts at the end of `<body>`.
- Root-relative URLs: `/css/app.css`, `/api/auth/login.php`.

## Markup
- Semantic elements first: `header`, `nav`, `main`, `section`, `form`, `button`, `table`. `div`/`span` only when nothing semantic fits.
- Links (`<a>`) navigate. Buttons (`<button>`) do things. Never a clickable `div`.
- Every input has a `<label>`. Use `for` + `id`.
- Use built-in form validation attributes (`type="email"`, `required`, `maxlength`, `minlength`) that match the server rules.
- `id` only for elements JS looks up. `camelCase` ids: `id="loginForm"`.

## Not allowed
- Inline `<script>` blocks and inline event handlers (`onclick="..."`). All JS lives in `.js` files.
- Inline `style` attributes and `<style>` blocks. All CSS lives in `.css` files.
- `<br>` for spacing. Use CSS.
- Tables for layout.

## CSS
- A vendored classless stylesheet in `css/vendor/` styles plain semantic HTML. Project styles go in one `css/app.css`, loaded after it.
- Add a class only when the classless base is not enough.
- Classes `kebab-case`: `.time-entry-row`.
- Style with classes and elements. Never style by `id`.
- Colors, spacing, and fonts that repeat are custom properties on `:root`: `--color-danger`.
- No `!important` except to override vendor CSS. Comment why.
- Order in `app.css`: custom properties, element overrides, layout, components, utilities.
- 4 spaces. One selector per line. One declaration per line.
