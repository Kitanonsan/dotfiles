;; -*- lexical-binding: t; -*-

(require 'package)

(setq package-archives '(("elpa" . "https://elpa.gnu.org/packages/")
                         ("elpa-devel" . "https://elpa.gnu.org/devel/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")))

(setq package-archive-priorities '(("melpa" . 3)
                                   ("elpa" . 2)
                                   ("nongnu" . 1)))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)

(setq use-package-always-ensure t)

(setq load-prefer-newer t)

(use-package compile-angel
  :demand t
  :config
  (push "/init.el" compile-angel-excluded-path-suffixes)
  (push "/early-init.el" compile-angel-excluded-path-suffixes)
  (push "/ks-env.el" compile-angel-excluded-path-suffixes)
  (compile-angel-on-load-mode 1))

(use-package exec-path-from-shell
  :config
  (when (or (daemonp)
            (memq window-system '(mac ns x pgtk)))
    (exec-path-from-shell-initialize)))

(use-package gcmh
  :config
  (gcmh-mode 1))

(make-directory (expand-file-name "emacs-temp-files/backup-files/" user-emacs-directory) t)
(make-directory (expand-file-name "emacs-temp-files/auto-save-files/" user-emacs-directory) t)
(make-directory (expand-file-name "emacs-temp-files/lock-files/" user-emacs-directory) t)

(setq backup-directory-alist `(("." . ,(expand-file-name "emacs-temp-files/backup-files/" user-emacs-directory))))
(setq auto-save-file-name-transforms `((".*" ,(expand-file-name "emacs-temp-files/auto-save-files/" user-emacs-directory) t)))
(setq lock-file-name-transforms `((".*" ,(expand-file-name "emacs-temp-files/lock-files/" user-emacs-directory) t)))

(delete-selection-mode 1)
(repeat-mode 1)

(setq global-auto-revert-non-file-buffers t)
(global-auto-revert-mode 1)

(setq-default indent-tabs-mode nil)
(setq-default tab-width 2)

(let ((env-file (expand-file-name "ks-env.el" user-emacs-directory)))
  (when (file-exists-p env-file)
    (load env-file)))

(defvar ks-default-font-size 110)
(defvar ks-default-variable-font-size 160)

(defun ks-set-font-faces ()
  (set-face-attribute 'default nil :family "Roboto Mono" :height ks-default-font-size :weight 'regular)
  (set-face-attribute 'italic nil :foundry "*")
  (set-face-attribute 'bold nil :foundry "*")
  (set-face-attribute 'bold-italic nil :foundry "*")
  (set-face-attribute 'fixed-pitch nil :family "Roboto Mono" :height ks-default-font-size :weight 'regular)
  (set-face-attribute 'variable-pitch nil :family "Inter" :height ks-default-variable-font-size :weight 'regular)
  (set-fontset-font t 'unicode (font-spec :family "JuliaMono") nil)
  (set-fontset-font t 'thai-iso8859-11 (font-spec :family "Sarabun") nil)
  (set-fontset-font t '(#xe000 . #xffdd) (font-spec :family "RobotoMono Nerd Font") nil))

(if (daemonp)
    (add-hook 'server-after-make-frame-hook
              (lambda ()
                (ks-set-font-faces)))
  (ks-set-font-faces))

(use-package nerd-icons)

(use-package modus-themes
  :config
  (setq modus-themes-mixed-fonts t)
  (setq modus-themes-common-palette-overrides
        '((bg-line-number-inactive unspecified)
          (bg-line-number-active unspecified)
          (border-mode-line-active unspecified)
          (border-mode-line-inactive unspecified)
          (cursor fg-main)
          (fringe unspecified)
          (fg-region unspecified)
          (bg-tab-other bg-tab-bar))))

(load-theme 'modus-operandi t)

(when (daemonp)
  (add-hook 'server-after-make-frame-hook (lambda () (enable-theme 'modus-operandi))))

(setq-default mode-line-format
              '("%e"
                mode-line-front-space
                mode-line-mule-info
                mode-line-client
                mode-line-modified
                mode-line-remote
                mode-line-window-dedicated
                mode-line-frame-identification
                mode-line-buffer-identification
                "  "
                mode-line-position
                mode-line-format-right-align
                " "
                (project-mode-line project-mode-line-format)
                (vc-mode vc-mode)
                " "
                mode-line-modes
                mode-line-misc-info
                " "))



(setq default-input-method "thai-kesmanee")

(use-package dired
  :ensure nil
  :hook (dired-mode . hl-line-mode)
  :bind (:map dired-mode-map
              ("C-+" . dired-create-empty-file))
  :config
  (setq dired-listing-switches "-alv --group-directories-first --time-style=long-iso")
  (setq delete-by-moving-to-trash t)
  (put 'dired-find-alternate-file 'disabled nil))

(use-package diredfl
  :after dired
  :hook
  (dired-mode . diredfl-mode)
  :config
  (set-face-attribute 'diredfl-dir-name nil :bold t))

(use-package dired-open
  :after dired
  :bind (:map dired-mode-map
              ("C-<return>" . dired-open-xdg)))

(use-package dired-preview
  :after dired
  :bind (:map dired-mode-map
              ("V" . dired-preview-mode))
  :config
  (setq dired-preview-max-size (* (expt 2 20) 10))
  (setq dired-preview-ignored-extensions
        (concat "\\."
                "\\(gz\\|"
                "zst\\|"
                "tar\\|"
                "xz\\|"
                "rar\\|"
                "zip\\|"
                "iso\\|"
                "epub"
                "\\)")))

(use-package ibuffer
  :ensure nil
  :bind
  ("C-x C-b" . ibuffer)
  :hook
  ((ibuffer-mode . hl-line-mode)
   (ibuffer-mode . (lambda () (ibuffer-switch-to-saved-filter-groups "Main"))))
  :config
  (setq ibuffer-show-empty-filter-groups nil)
  (setq ibuffer-saved-filter-groups
	      '(("Main"
	         ("C/C++" (or
		                 (mode . c-mode)
                     (mode . c-ts-mode)
		                 (mode . c++-mode)
		                 (mode . c++-ts-mode)
		                 (mode . c-or-c++-mode)
		                 (mode . c-or-c++-ts-mode)))
	         ("Bash" (or
		                (mode . sh-mode)
		                (mode . bash-ts-mode)))
	         ("Emacs Lisp" (mode . emacs-lisp-mode))
	         ("TypeScript" (or
			                    (mode . typescript-mode)
			                    (mode . typescript-tsx-mode)
			                    (mode . typescript-ts-mode)
			                    (mode . tsx-ts-mode)))
	         ("JavaScript" (or
			                    (mode . js-mode)
			                    (mode . js-ts-mode)))
	         ("CSS" (or
		               (mode . css-mode)
		               (mode . css-ts-mode)))
	         ("JSON" (or
		                (mode . js-json-mode)
		                (mode . json-ts-mode)))
	         ("Config" (or
		                  (mode . conf-mode)
		                  (mode . conf-unix-mode)))
	         ("Org" (mode . org-mode))
	         ("Markdown" (or
			                  (mode . markdown-mode)
			                  (mode . markdown-ts-mode)))
	         ("Text" (mode . text-mode))
	         ("Image" (mode . image-mode))
	         ("PDF" (mode . pdf-view-mode))
	         ("Ready Player" (mode . ready-player-major-mode))
	         ("Archive" (or
		                   (mode . tar-mode)
		                   (mode . archive-mode)))
	         ("Dired" (mode . dired-mode))
	         ("Grep" (mode . grep-mode))
	         ("Embark Collect" (mode . embark-collect-mode))
	         ("Magit" (or
                     (mode . magit-blame-mode)
                     (mode . magit-cherry-mode)
                     (mode . magit-diff-mode)
                     (mode . magit-log-mode)
		                 (mode . magit-process-mode)
		                 (mode . magit-revision-mode)
		                 (mode . magit-status-mode)))
	         ("Eshell" (mode . eshell-mode))
	         ("Shell" (or
		                 (mode . shell-mode)
		                 (mode . shell-command-mode)))
	         ("Terminal" (or
			                  (mode . ghostel-mode)
			                  (mode . term-mode)))))))

(setq trusted-content '("~/Projects/"
                        "~/Study/"))
(setq project-mode-line t)

(eval-after-load 'grep
  '(progn
     (add-to-list 'grep-find-ignored-files "tsconfig.tsbuildinfo")))

(setq tab-bar-close-button-show nil)
(setq tab-bar-new-button-show nil)
(setq tab-bar-show 1)

(setq ediff-split-window-function 'split-window-horizontally
      ediff-window-setup-function 'ediff-setup-windows-plain)

(defun ks-eshell-setup ()
  (add-hook 'eshell-pre-command-hook 'eshell-save-some-history)
  (add-to-list 'eshell-output-filter-functions 'eshell-truncate-buffer)
  (setq eshell-history-size 1000
	      eshell-buffer-maximum-lines 7000
	      eshell-hist-ignoredups t
	      eshell-destroy-buffer-when-process-dies t
	      eshell-scroll-to-bottom-on-input t))

(use-package eshell
  :ensure nil
  :bind ("C-c e" . eshell)
  :hook (eshell-first-time-mode . ks-eshell-setup)
  :config
  (defun ks-eshell-prompt-function ()
    (let (user at system semicolon directory git-branch-unparsed git-branch prompt)
      (setq user (propertize (user-login-name) 'face `(:foreground ,(face-foreground 'default) :weight bold)))
      (setq at (propertize "@" 'face `(:foreground ,(face-foreground 'default) :weight bold)))
      (setq system (propertize (system-name) 'face `(:foreground ,(face-foreground 'default) :weight bold)))
      (setq semicolon (propertize ":" 'face `(:foreground ,(face-foreground 'default) :weight bold)))
      (setq directory (propertize (format "%s "(abbreviate-file-name (eshell/pwd))) 'face `(:foreground ,(face-foreground 'term-color-green) :weight bold)))
      (setq git-branch-unparsed (shell-command-to-string "git symbolic-ref --short HEAD 2>/dev/null"))
      (setq git-branch (propertize (if (string= git-branch-unparsed "") "" (concat "[" (substring git-branch-unparsed 0 -1) "] ")) 'face `(:foreground ,(face-foreground 'term-color-cyan) :weight bold)))
      (setq prompt (propertize (if (= (user-uid) 0) "#" "$") 'face `(:foreground ,(face-foreground 'default) :weight bold)))
      (propertize (concat user at system semicolon directory git-branch prompt (propertize " " 'face `(:weight regular))) 'read-only t)))
  (setq eshell-prompt-function 'ks-eshell-prompt-function))

(use-package which-key
  :ensure nil
  :config
  (setq which-key-idle-delay 0.5)
  (setq which-key-idle-secondary-delay 0.2)
  (setq which-key-use-C-h-commands nil)
  (which-key-mode 1))

(use-package windmove
  :ensure nil
  :config
  (windmove-default-keybindings))



(use-package vertico
  :custom
  (vertico-cycle t)
  :init
  (vertico-mode))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package consult
  :bind 
  (("C-c h" . consult-history)
   ("C-c i" . consult-info)
   ("C-h M-m" . consult-man)
   ([remap Info-search] . consult-info)
   ("C-x M-:" . consult-complex-command)
   ("C-x b" . consult-buffer)
   ("C-x 4 b" . consult-buffer-other-window)
   ("C-x 5 b" . consult-buffer-other-frame)
   ("C-x t b" . consult-buffer-other-tab)
   ("C-x r b" . consult-bookmark)
   ("C-x p b" . consult-project-buffer)
   ("M-#" . consult-register-load)
   ("M-'" . consult-register-store)
   ("C-M-#" . consult-register)
   ("M-y" . consult-yank-pop)
   ("M-g e" . consult-compile-error)
   ("M-g r" . consult-grep-match)
   ("M-g f" . consult-flymake)
   ("M-g g" . consult-goto-line)
   ("M-g M-g" . consult-goto-line)
   ("M-g o" . consult-outline)
   ("M-g *" . consult-org-heading)
   ("M-g m" . consult-mark)
   ("M-g k" . consult-global-mark)
   ("M-g i" . consult-imenu)
   ("M-g I" . consult-imenu-multi)
   ("M-g l" . consult-line)
   ("M-g L" . consult-line-multi)
   ("M-s M-x" . consult-mode-command)
   ("M-s d" . consult-find)
   ("M-s c" . consult-locate)
   ("M-s g" . consult-grep)
   ("M-s G" . consult-git-grep)
   ("M-s r" . consult-ripgrep)
   ("M-s m" . consult-kmacro)
   ("M-s k" . consult-keep-lines)
   ("M-s u" . consult-focus-lines)
   ("M-s e" . consult-isearch-history)
   :map isearch-mode-map
   ("M-e" . consult-isearch-history)
   ("M-s e" . consult-isearch-history)
   ("M-g l" . consult-line)
   ("M-g L" . consult-line-multi)
   :map minibuffer-local-map
   ("M-s" . consult-history)
   ("M-r" . consult-history))
  :config
  (setq completion-in-region-function #'consult-completion-in-region)
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep consult-man
   consult-bookmark consult-recent-file consult-xref
   consult-source-bookmark consult-source-file-register
   consult-source-recent-file consult-source-project-recent-file
   :preview-key "M-."))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) 
  (completion-pcm-leading-wildcard t))

(use-package embark
  :bind
  ("C-." . embark-act)
  :config
  (add-to-list 'display-buffer-alist
	             '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
		             nil
		             (window-parameters (mode-line-format . none))))
  (setq prefix-help-command #'embark-prefix-help-command)
  (setq enable-recursive-minibuffers t)
  (setq embark-indicators
        '(embark-minimal-indicator
          embark-highlight-indicator
          embark-isearch-highlight-indicator)))

(use-package embark-consult)

(use-package helpful
  :bind
  ([remap describe-function] . helpful-callable)
  ([remap describe-variable] . helpful-variable)
  ([remap describe-command] . helpful-command)
  ([remap describe-key] . helpful-key))

(use-package wgrep
  :commands (wgrep-change-to-wgrep-mode))

(use-package visual-replace
  :config
  (visual-replace-global-mode 1)
  (setq visual-replace-display-total t)
  (define-key visual-replace-mode-map (kbd "C-l")
              visual-replace-secondary-mode-map))

(use-package multiple-cursors
  :bind (("C-<" . mc/mark-previous-like-this)
	       ("C->" . mc/mark-next-like-this)
	       ("C-|" . mc/edit-lines)
	       ("C-M-<" . mc/unmark-previous-like-this)
	       ("C-M->". mc/unmark-next-like-this)))

(use-package iedit)

(use-package expreg
  :bind (("C-=" . expreg-expand)
	       ("C--" . expreg-contract)))

(use-package magit
  :custom
  (magit-display-buffer-function #'magit-display-buffer-fullframe-status-v1))

(use-package diff-hl
  :hook (magit-post-refresh . diff-hl-magit-post-refresh)
  :bind (("C-c D g" . global-diff-hl-mode)
	       ("C-c D d" . diff-hl-dired-mode)))

(use-package ghostel
  :hook ((eshell-load . ghostel-eshell-visual-command-mode)
	       (after-init . ghostel-compile-global-mode)
	       (after-init . ghostel-shell-command-global-mode)
	       (after-init . ghostel-comint-global-mode))
  :bind (("C-c t" . ghostel)
 	       :map ghostel-semi-char-mode-map
 	       ("C-k"  . ghostel-send-C-k-and-kill)
 	       :map project-prefix-map
 	       ("t" . ghostel-project)
 	       ("T" . ghostel-project-list-buffers))
  :config
  (make-directory (expand-file-name "ghostel-module/" user-emacs-directory) t)
  (setq ghostel-module-directory (expand-file-name "ghostel-module/" user-emacs-directory))
  (defun ghostel-send-C-k-and-kill ()
    (interactive)
    (kill-ring-save (point) (line-end-position))
    (ghostel-send-key "k" "ctrl")))

(use-package consult-ghostel
  :hook (after-init . consult-ghostel-mode)
  :bind (:map ghostel-semi-char-mode-map
	            ("C-c h" . consult-ghostel-history)))

(defun ks-terminal-buffer-setup ()
  (setq-local truncate-lines t)
  (setq-local nobreak-char-display nil)
  (setq-local bidi-paragraph-direction 'left-to-right)
  (setq-local bidi-inhibit-bpa t)
  (setq-local scroll-conservatively most-positive-fixnum)
  (setq-local hscroll-margin 0)
  (setq-local scroll-margin 0)
  (setq-local auto-hscroll-mode nil)
  (setq-local process-adaptive-read-buffering nil))

(add-hook 'ghostel-mode-hook 'ks-terminal-buffer-setup)

(use-package ready-player
  :config
  (setq ready-player-autoplay nil)
  (ready-player-mode 1))

(use-package pdf-tools
  :config
  (pdf-tools-install t))

(defun ks-org-minor-mode-setup ()
  (variable-pitch-mode 1)
  (visual-line-mode 1)
  (org-indent-mode 1))
(add-hook 'org-mode-hook 'ks-org-minor-mode-setup)

(defun ks-org-headline-height-setup ()
  (dolist (face '((org-document-title . 2.0)
		              (org-level-1 . 1.7)
                  (org-level-2 . 1.4)
                  (org-level-3 . 1.3)
                  (org-level-4 . 1.2)
                  (org-level-5 . 1.1)
                  (org-level-6 . 1.1)
                  (org-level-7 . 1.1)
                  (org-level-8 . 1.1)))
    (set-face-attribute (car face) nil  :height (cdr face))))
(add-hook 'org-mode-hook 'ks-org-headline-height-setup)

(use-package org
  :commands (org-agenda)
  :bind ("C-c a" . org-agenda)
  :config
  (setq org-hide-emphasis-markers t)
  (setq org-hide-leading-stars t)
  (setq org-ellipsis " …")
  (setq org-auto-align-tags nil)
  (setq org-tags-column 0)
  (setq org-agenda-tags-column 0)
  
  (make-directory (expand-file-name "org-files/" user-emacs-directory) t)
  (setq org-directory (expand-file-name "org-files/" user-emacs-directory))
  (make-directory (expand-file-name "org-files/org-agenda-files/" user-emacs-directory) t)
  (setq org-agenda-files (list (expand-file-name "org-files/org-agenda-files/" user-emacs-directory)))

  (setq org-imenu-depth 8)
  (setq org-agenda-start-with-log-mode t)
  (setq org-log-done 'time)
  (setq org-log-into-drawer t))

(use-package org-superstar
  :after org
  :hook (org-mode . org-superstar-mode)
  :config
  (setq org-superstar-headline-bullets-list '("◉" "•" "◦" "‣" "·"))
  (setq org-superstar-cycle-headline-bullets -2))

(use-package visual-fill-column
  :after org
  :config
  (defun ks-visual-fill ()
    (setq visual-fill-column-width 110
	        visual-fill-column-center-text t)
    (setq-local split-width-threshold 110)
    (visual-fill-column-mode 1))
  :hook (org-mode . ks-visual-fill))

(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (python .t)))

(setq org-confirm-babel-evaluate nil)

(require 'org-tempo)

(add-to-list 'org-structure-template-alist '("sh" . "src shell"))
(add-to-list 'org-structure-template-alist '("el" . "src emacs-lisp"))
(add-to-list 'org-structure-template-alist '("py" . "src python"))



(use-package mw-thesaurus
  :commands (mw-thesaurus-look-up-dwim)
  :config
  (when (and (featurep 'ks-env) (boundp 'ks-thesaurus-api-key))
    (setq mw-thesaurus-api-key ks-thesaurus-api-key))
  :bind
  (("C-c M" . mw-thesaurus-lookup)
   ("C-c m" . mw-thesaurus-lookup-dwim)))

(use-package jinx
  :bind (("C-c M-$" . jinx-mode)
         ("M-$" . jinx-correct)
         ("C-M-$" . jinx-languages)))

(use-package lsp-ltex-plus
  :bind
  ("C-c L" . lsp-ltex-plus-mode)
  :config
  (make-directory (expand-file-name "ltex-plus-language-server/" user-emacs-directory) t)
  (setq lsp-ltex-plus-ltex-ls-path (expand-file-name "ltex-plus-language-server/" user-emacs-directory))
  :custom
  (lsp-ltex-plus-idle-delay 0.4)
  (lsp-ltex-plus-check-programming-languages nil)
  (lsp-ltex-plus-additional-rules-enable-picky-rules t))

(use-package markdown-mode)

(defun ks-toggle-prog-display-line-numbers ()
  (interactive)
  (let ((enable-p (not (memq 'display-line-numbers-mode prog-mode-hook))))
    (if enable-p
        (add-hook 'prog-mode-hook 'display-line-numbers-mode)
      (remove-hook 'prog-mode-hook 'display-line-numbers-mode))
    (dolist (buffer (buffer-list))
      (with-current-buffer buffer
	      (when (derived-mode-p 'prog-mode)
          (display-line-numbers-mode (if enable-p 1 0)))))))

(global-set-key (kbd "C-c N") 'ks-toggle-prog-display-line-numbers)

(use-package eglot
  :bind (("C-c E c" . eglot)
	       :map eglot-mode-map
	       ("C-c E a" . eglot-code-actions)
	       ("C-c E r" . eglot-rename)
	       ("C-c E R" . eglot-reconnect)
	       ("C-c E l" . eglot-list-connections))
  :config
  (setq eglot-autoshutdown t)
  (setq eglot-sync-connect nil)
  (setq eglot-events-buffer-config '(:size 0 :format short))
  (setq eglot-report-progress nil)
  (setq eglot-code-action-indications nil))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-ignored-server-capabilities :inlayHintProvider)
  (add-to-list 'eglot-ignored-server-capabilities :documentHighlightProvider)
  (add-to-list 'eglot-ignored-server-capabilities :semanticTokensProvider))

(use-package dape)

(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt)
  :config
  (setq treesit-font-lock-level 4)
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(use-package corfu
  :init
  (global-corfu-mode)
  :hook ((eglot-managed-mode . (lambda () (setq-local corfu-auto t) (corfu-mode 1)))
	       (emacs-lisp-mode . (lambda () (setq-local corfu-auto t))))
  :config
  (add-hook 'corfu-mode-hook
            (lambda ()
              (setq-local completion-styles '(basic)
			                    completion-category-overrides nil
			                    completion-category-defaults nil)))
  :custom
  (corfu-auto-delay 0.2)
  (corfu-auto-prefix 3)
  (corfu-on-exact-match 'insert)
  (corfu-quit-no-match t)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  (corfu-border-width 0))

(use-package cape
  :bind ("C-c p" . cape-prefix-map)
  :config
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-elisp-block))

(use-package yasnippet
  :bind ("C-c y" . yas-insert-snippet)
  :hook (prog-mode . yas-minor-mode)
  :config
  (yas-reload-all))

(use-package yasnippet-snippets
  :after yasnippet)

(use-package apheleia
  :hook (eglot-managed-mode . apheleia-mode)
  :bind
  ("C-c f". apheleia-format-buffer)
  :config
  (setf (alist-get 'prettier-typescript apheleia-formatters)
	      '("apheleia-npx" "prettier" "--stdin-filepath" filepath "--parser=typescript" "--use-tabs" "false" "--tab-width" "2"))
  (setf (alist-get 'prettier-json apheleia-formatters)
	      '("apheleia-npx" "prettier" "--stdin-filepath" filepath "--parser=json" "--use-tabs" "false" "--tab-width" "2")))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package smartparens
  :init
  (smartparens-global-mode)
  :bind
  (:map smartparens-mode-map
   ("C-: f" . sp-forward-sexp)
   ("C-: b" . sp-backward-sexp)
   ("C-: a" . sp-beginning-of-sexp)
   ("C-: e" . sp-end-of-sexp)
   ("C-: r" . sp-rewrap-sexp)
   ("C-: u" . sp-unwrap-sexp)
   ("C-: i" . sp-change-enclosing)
   ("C-: I" . sp-change-inner)
   ("C-: k" . sp-kill-sexp)
   ("C-: w" . sp-copy-sexp)
   ("C-: F" . sp-select-next-thing)
   ("C-: B" . sp-select-previous-thing))
  :config
  (require 'smartparens-config)
  (setq sp-highlight-pair-overlay nil
        sp-highlight-wrap-overlay nil
        sp-highlight-wrap-tag-overlay nil))

(use-package evil-nerd-commenter
  :bind
  ("M-/" . evilnc-comment-or-uncomment-lines))

(use-package dumb-jump
  :custom
  (dumb-jump-prefer-searcher 'rg)
  (xref-show-definitions-function #'consult-xref)
  :config
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate))
