![](logos/banner.png)

<p align="center">
  <b>Lightweight notification library for Garry's Mod</b>
</p>

---

## ENotify

**ENotify** is a lightweight library for showing simple notifications on the client. It is designed to be a drop-in replacement for standard GMod notifications, offering better visual control, smooth fading, and a built-in progress bar without relying on external dependencies.

---

## Usage

To display a notification, simply call `ENotify.Notify`:

```lua
-- ENotify.Notify(text, icon, duration, color)
ENotify.Notify("Hello, world!", "icon16/accept.png", 5, Color(30, 30, 30, 230))
