;; -*- lexical-binding: t; -*-

(setq inhibit-startup-message t)
(setq warning-suppress-types '((defvaralias) (lexical-binding)))
(setq warning-inhibit-types '((files missing-lexbind-cookie)))
(setq native-comp-async-report-warnings-errors nil)

(setq frame-resize-pixelwise t)
(setq frame-inhibit-implied-resize t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))

(setq-default pgtk-wait-for-event-timeout 0.001)

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(blink-cursor-mode -1)

(when (eq system-type 'gnu/linux)
  (setq read-process-output-max (* 1024 1024)))

(setq package-enable-at-startup nil)
