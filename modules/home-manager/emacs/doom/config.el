;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Encar Salazar"
      user-mail-address "nekomangini.dev@gmail.com")

;; sylphiette -> custom-sylphiette.el, roxy -> custom-roxy.el
(defconst my-host (car (split-string (system-name) "\\.")))

(setq custom-file
      (expand-file-name (format "custom-%s.el" my-host) doom-user-dir))

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 12))

;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; (setq doom-theme 'doom-one)

;; neon
;; (setq doom-theme 'doom-outrun-electric)
;; (setq doom-theme 'doom-shades-of-purple)
;; (setq doom-theme 'doom-challenger-deep)

;; ef theme
;; (setq doom-theme 'ef-duo-dark)
;; (setq doom-theme 'ef-maris-dark)
;; (setq doom-theme 'ef-symbiosis)
;; (setq doom-theme 'ef-deuteranopia-dark)
;; (setq doom-theme 'ef-bio)
;; (setq doom-theme 'ef-atlantis)
;; (setq doom-theme 'ef-fig)
;; (setq doom-theme 'ef-cherie)


;; Doom
(setq doom-theme 'doom-acario-dark)
;; (setq doom-theme 'doom-ayu-dark)
;; (setq doom-theme 'doom-gruvbox)
;; (setq doom-theme 'doom-zenburn)
;; (setq doom-theme 'doom-solarized-dark-high-contrast)
;; (setq doom-theme 'doom-solarized-dark)
;; (setq doom-theme 'doom-tokyo-night)
;; (setq doom-theme 'doom-oksolar-dark)
;; (setq doom-theme 'doom-moonlight)
;; (setq doom-theme 'modus-vivendi)

(set-frame-parameter nil 'screen-gamma 1.8)

(setq display-line-numbers-type 'relative)

(after! evil
  (setq evil-escape-key-sequence "jk")
  (setq evil-escape-delay 0.2)
  (evil-escape-mode +1))

;; set shell from POSIX to bash
;; Tell Emacs to use a POSIX shell (Bash) for internal processes
;; Use the NixOS path for Bash for maximum reliability
(setq shell-file-name (executable-find "bash"))
;; (setq shell-file-name "/run/current-system/sw/bin/bash")

;; Use Fish for interactive terminals in Emacs
;; Use the NixOS path for Fish
(setq-default explicit-shell-file-name "/run/current-system/sw/bin/fish")

;; Uncommented out because I am now using vterm; comment out for eshell
(setq-default vterm-shell "/run/current-system/sw/bin/fish")

;;; ============================================================================
;;; COMPLETION (Vertico + Orderless + Consult)
;;; ============================================================================

(after! vertico
  ;; Visual minimal display
  (setq vertico-count 16
        vertico-cycle t
        vertico-resize t
        vertico-sort-function #'vertico-sort-history-alpha)

  ;; Directory navigation helpers
  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy)
  (define-key vertico-map (kbd "DEL") #'vertico-directory-delete-char)
  (define-key vertico-map (kbd "M-DEL") #'vertico-directory-delete-word)

  ;; Quick navigation
  (define-key vertico-map (kbd "C-j") #'vertico-next)
  (define-key vertico-map (kbd "C-k") #'vertico-previous)
  (define-key vertico-map (kbd "M-RET") #'vertico-exit-input)

  ;; History navigation
  (define-key vertico-map (kbd "M-p") #'vertico-previous-history)
  (define-key vertico-map (kbd "M-n") #'vertico-next-history)
  (define-key vertico-map (kbd "C-r") #'consult-history))

;; Configure orderless for better filtering
(after! orderless
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles basic partial-completion orderless))))

  (setq orderless-component-separator #'orderless-escapable-split-on-space
        orderless-matching-styles '(orderless-literal
                                    orderless-prefixes
                                    orderless-initialism
                                    orderless-regexp)))

;; Enhanced marginalia annotations
(after! marginalia
  (setq marginalia-annotators '(marginalia-annotators-heavy marginalia-annotators-light nil))
  ;; Show more details in marginalia
  (setq marginalia-max-relative-age 0
        marginalia-align 'right))

;; Configure consult
(after! consult
  (setq consult-preview-key "M-."
        consult-line-numbers-widen t
        consult-async-min-input 2
        consult-async-refresh-delay 0.15)

  (consult-customize
   consult-theme consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any)))

;; Embark for quick actions
(map! :leader
      (:prefix ("k" . "embark")
       :desc "Embark act" "a" #'embark-act
       :desc "Embark dwim" "d" #'embark-dwim
       :desc "Embark collect" "c" #'embark-collect))

;; Consult-dir for directory jumping
(use-package! consult-dir
  :bind (("C-x C-d" . consult-dir)
         :map vertico-map
         ("C-x C-d" . consult-dir)
         ("C-x C-j" . consult-dir-jump-file)))

;; Dirvish
(map! :leader
      :desc "Dirvish" "e" #'dirvish)

;;; ============================================================================
;; AUTO COMPLETION SETUP
;;; ============================================================================

;; (after! company
;;   (setq company-idle-delay 0.2
;;         company-minimum-prefix-length 2)

;;   (setq company-backends
;;         '((company-capf          ; LSP completions (primary)
;;            company-keywords      ; Language keywords
;;            company-dabbrev-code) ; Code words
;;           company-files          ; File paths (separate, own group)
;;           company-dabbrev))      ; Regular words (separate, own group)

;;   ;; Allow company-capf to merge with other backends
;;   (setq company-capf-annotation-rotate-to-front t)
;;   (setq lsp-completion-provider :capf))

;; (after! company
;;   ;; How fast the popup appears after you stop typing
;;   (setq company-idle-delay 0.2
;;         ;; How many characters before suggestions appear
;;         company-minimum-prefix-length 2
;;         ;; Show numbers next to candidates (M-1, M-2 to select)
;;         company-show-quick-access t
;;         ;; Wrap around when navigating candidates
;;         company-selection-wrap-around t
;;         ;; Don't downcase completions
;;         company-dabbrev-downcase nil
;;         ;; Search completions across all open buffers
;;         company-dabbrev-other-buffers t)
;;   (add-to-list 'company-backends 'company-files))

(after! company
  (setq company-minimum-prefix-length 1        ;; More aggressive
        company-idle-delay 0.1                 ;; Faster popup
        company-show-quick-access t
        company-tooltip-limit 20               ;; Show more options
        company-tooltip-align-annotations t    ;; Align annotations nicely
        company-selection-wrap-around t        ;; Wrap around results
        company-dabbrev-downcase nil           ;; Keep original casing
        company-dabbrev-other-buffers t)       ;; Search other buffers

  ;; Prioritize company-files for path completion
  (setq company-backends (cons 'company-files (delete 'company-files company-backends)))

  ;; Better file path completion
  (setq company-files-exclusions nil
        company-files-chop-trailing-slash t)

  ;; Enable completion at point for file paths
  (defun my/enable-path-completion ()
    "Enable file path completion using company."
    (setq-local company-backends
                (cons 'company-files company-backends)))

  ;; Enable for all major modes
  (add-hook 'after-change-major-mode-hook #'my/enable-path-completion)

  ;; Smart path detection function
  (defun my/looks-like-path-p (input)
    "Check if INPUT looks like a file path."
    (or (string-match-p "^/" input)               ;; Absolute path
        (string-match-p "^~/" input)              ;; Home directory
        (string-match-p "^\\.\\{1,2\\}/" input))) ;; Relative path

  ;; Custom path completion trigger
  (defun my/company-path-trigger (command &optional arg &rest ignored)
    "Company backend that triggers file completion for path-like input."
    (interactive (list 'interactive))
    (cl-case command
      (interactive (company-begin-backend 'company-files))
      (prefix (when (my/looks-like-path-p (or (company-grab-line "\\([^ ]*\\)" 1) ""))
                (company-files 'prefix)))
      (t (apply 'company-files command arg ignored))))

  ;; Add the custom path trigger
  (add-to-list 'company-backends 'my/company-path-trigger))

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
;; NOTE: old directory (setq org-directory "/run/media/nekomangini/D/emacs-org-sync/")
;; (setq org-directory "/mnt/D/notes")
;; (setq org-directory "/home/nekomangini/notes/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').

;;; ============================================================================
;;; ORG-MODE CONFIGURATION
;;; ============================================================================

(after! org
  ;; Canonical location
  (setq org-directory "~/notes/")

  ;; ─────────────────────────────────────────────────────────────────────────
  ;; TODO keywords
  ;; ─────────────────────────────────────────────────────────────────────────
  (setq org-todo-keywords
        '((sequence "TODO(t)" "IN-PROGRESS(p)" "WAITING(w)" "READING(r)" "WATCHING(h)" "NOTE(n)" "WARN(a)" "FIX(f)" "|" "DONE(d)" "CANCELLED(c)")))

  ;; Customize todo keyword faces
  (setq org-todo-keyword-faces
        '(("TODO" . (:foreground "#fabd2f" :weight bold))
          ("IN-PROGRESS" . (:foreground "#8ec07c" :weight bold))
          ("WAITING" . (:foreground "#fe8019" :weight bold))
          ("READING" . (:foreground "#8ec07c" :weight bold))
          ("WATCHING" . (:foreground "#8ec07c" :weight bold))
          ("WARN" . (:foreground "#fe8019" :weight bold :background "#3c3836"))
          ("FIX" . (:foreground "#fb4934" :weight bold :underline t))
          ("NOTE" . (:foreground "#83a598" :weight bold :slant italic))
          ("CANCELLED" . (:foreground "#928374" :strike-through t :slant italic))
          ("DONE" . (:foreground "#928374" :weight normal :slant italic)))))

;; ─────────────────────────────────────────────────────────────────────────
;; DYNAMIC ORG-AGENDA-FILES (auto-add/remove based on TODOs)
;; ─────────────────────────────────────────────────────────────────────────

;; Check if current buffer contains a TODO item
(defun my/agenda-file-p ()
  "Check if current buffer contains a TODO item."
  (org-element-map
      (org-element-parse-buffer 'headline)
      'headline
    (lambda (h)
      (eq (org-element-property :todo-type h) 'todo))
    nil 'first-match))

;; Update org-agenda-files dynamically
(defun my/org-agenda-update-files (&rest _)
  "Add/remove current file from org-agenda-files based on TODO items."
  (when (and (derived-mode-p 'org-mode) (buffer-file-name))
    (let ((file-name (file-truename (buffer-file-name))))
      (if (my/agenda-file-p)
          ;; If file has TODO, add it
          (add-to-list 'org-agenda-files file-name)
        ;; If no TODO, remove it
        (setq org-agenda-files (delete file-name org-agenda-files))))))

;; Clean up non-existent files from org-agenda-files
(defun my/org-agenda-cleanup-files (&rest _)
  "Remove non-existent files from org-agenda-files."
  (setq org-agenda-files
        (seq-filter #'file-exists-p org-agenda-files)))

;; Add hooks to update on file open and save
(add-hook 'org-mode-hook
          (lambda ()
            (add-hook 'find-file-hook #'my/org-agenda-update-files nil t)
            (add-hook 'before-save-hook #'my/org-agenda-update-files nil t)))

;; Clean up before showing agenda
(advice-add 'org-agenda :before #'my/org-agenda-cleanup-files)
(advice-add 'org-todo-list :before #'my/org-agenda-cleanup-files)

;; Initialize with base directories (dynamic will expand from here)
(setq org-agenda-files
      '("~/notes/inbox.org"
        "~/notes/journal/daily/"
        "~/notes/journal/weekly/"
        "~/notes/journal/dream/"
        "~/notes/journal/profit/"
        "~/notes/journal/motorcycle/"
        "~/notes/journal/bike/"
        "~/notes/journal/spanish/"))

;; Remember org-agenda-files between sessions
;; (add-to-list 'savehist-additional-variables 'org-agenda-files)
(after! savehist
  (setq savehist-additional-variables '(kill-ring search-ring regexp-search-ring)))

;; ─────────────────────────────────────────────────────────────────────────
;; Agenda settings
;; ─────────────────────────────────────────────────────────────────────────

(setq org-agenda-start-on-weekday 1
      org-agenda-span 7
      org-agenda-skip-scheduled-if-done t
      org-agenda-skip-deadline-if-done t
      org-agenda-skip-timestamp-if-done t
      org-agenda-time-grid '((daily today require-timed)
                             (800 1000 1200 1400 1600 1800 2000)
                             "......" "────────────────")
      org-agenda-current-time-string "◀── now ───────────────────────────────────────────────"
      org-agenda-prefix-format '((agenda . " %i %-12:c%?-12t% s")
                                 (todo . " %i %-12:c")
                                 (tags . " %i %-12:c")
                                 (search . " %i %-12:c"))
      org-agenda-block-separator ?─
      org-agenda-show-all-dates nil
      org-agenda-use-time-grid t
      org-agenda-timegrid-use-ampm nil
      org-tags-column -77)

;; ─────────────────────────────────────────────────────────────────────────
;; Custom agenda views
;; ─────────────────────────────────────────────────────────────────────────

(setq org-agenda-custom-commands
      '(("a" "My Agenda"
         ((agenda ""
                  ((org-agenda-overriding-header "📅 Week Agenda")
                   (org-agenda-span 7)
                   (org-agenda-start-day "0d")
                   (org-agenda-show-all-dates t)))
          (todo "TODO"
                ((org-agenda-overriding-header "\n📋 Tasks")
                 (org-agenda-sorting-strategy '(priority-down category-keep))))
          (todo "IN-PROGRESS"
                ((org-agenda-overriding-header "\n🔄 In Progress")))
          (todo "WAITING"
                ((org-agenda-overriding-header "\n⏳ Waiting On")))
          (todo "WARN"
                ((org-agenda-overriding-header "\n⚠️ Warnings")))
          (todo "FIX"
                ((org-agenda-overriding-header "\n🔧 Fix")))
          (todo "NOTE"
                ((org-agenda-overriding-header "\n📝 Notes")))
          (todo "WATCHING"
                ((org-agenda-overriding-header "\n Watching")))
          (todo "READING"
                ((org-agenda-overriding-header "\n Reading"))))
         ((org-agenda-compact-blocks nil)))
        ("w" "Work Week"
         ((agenda ""
                  ((org-agenda-overriding-header "Work Week")
                   (org-agenda-span 5)
                   (org-agenda-start-on-weekday 1)
                   (org-agenda-start-day "0d")))
          (tags-todo "+work"
                     ((org-agenda-overriding-header "\n💼 Work Tasks"))))
         ((org-agenda-compact-blocks nil)))
        ("t" "Today"
         ((agenda ""
                  ((org-agenda-overriding-header "Today")
                   (org-agenda-span 1)
                   (org-agenda-start-day "0d")))
          (todo "TODO"
                ((org-agenda-overriding-header "\nTasks")))
          (todo "NOTE"
                ((org-agenda-overriding-header "\nNotes"))))
         ((org-agenda-compact-blocks nil)))))

;; ─────────────────────────────────────────────────────────────────────────
;; Capture templates
;; ─────────────────────────────────────────────────────────────────────────

(after! org-capture
  (setq org-capture-templates
        '(;; Inbox
          ("i" "Inbox" entry
           (file "~/notes/inbox.org")
           "* %?\n%U\n"
           :empty-lines 1)

          ;; Daily log with FULL TEMPLATE
          ("d" "Daily" plain
           (file
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d"))
                     (path (format "~/notes/journal/daily/%s/%s.org" year date)))
                (make-directory (file-name-directory path) t)
                path)))
           "%?"
           :unnarrowed t
           :hook (lambda () (yas-expand-snippet (yas-lookup-snippet "Daily Log Entry"))))

          ;; Specialized logs
          ("r" "Dream" entry
           (file+headline
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d")))
                (format "~/notes/journal/dream/%s/%s.org" year date)))
            "Dream")
           "* %?\n%U\n"
           :empty-lines 1)

          ("p" "Profit" entry
           (file+headline
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d")))
                (format "~/notes/journal/profit/%s/%s.org" year date)))
            "Notes")
           "* %?\n%U\n"
           :empty-lines 1)

          ("m" "Motorcycle" entry
           (file+headline
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d")))
                (format "~/notes/journal/motorcycle/%s/%s.org" year date)))
            "Motorcycle Notes")
           "* %?\n%U\n"
           :empty-lines 1)

          ("b" "Bike" entry
           (file+headline
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d")))
                (format "~/notes/journal/bike/%s/%s.org" year date)))
            "Bike Notes")
           "* %?\n%U\n"
           :empty-lines 1)

          ("s" "Spanish" entry
           (file+headline
            (lambda ()
              (let* ((year (format-time-string "%Y"))
                     (date (format-time-string "%Y-%m-%d")))
                (format "~/notes/journal/spanish/%s/%s.org" year date)))
            "Notes")
           "* %?\n%U\n"
           :empty-lines 1))))

(use-package org-auto-tangle
  :defer t
  :hook (org-mode . org-auto-tangle-mode)
  :config
  (setq org-auto-tangle-default t))

(setq org-roam-directory "~/notes/roam/")

;;; ============================================================================
;; DART/FLUTTER SETUP
;;; ============================================================================

;; (after! lsp-dart
;;   (setq lsp-dart-sdk-dir
;;         (or (getenv "DART_SDK")        ; try Nix env var first
;;             (string-trim               ; fall back to runtime resolution
;;              (shell-command-to-string
;;               "dirname $(dirname $(readlink -f $(which dart)))")))
;;         lsp-dart-flutter-sdk-dir
;;         (or (getenv "FLUTTER_ROOT")
;;             (string-trim
;;              (shell-command-to-string
;;               "dirname $(readlink -f $(which flutter))")))))

;; (after! lsp-dart
;;   (setq lsp-dart-sdk-dir (getenv "DART_SDK")
;;         lsp-dart-flutter-sdk-dir (getenv "FLUTTER_ROOT")))

;; (after! flutter
;;   (setq flutter-sdk-path (file-name-as-directory (getenv "FLUTTER_ROOT"))))

(after! lsp-dart
  (when-let ((dart (getenv "DART_SDK")))        (setq lsp-dart-sdk-dir dart))
  (when-let ((flutter (getenv "FLUTTER_ROOT"))) (setq lsp-dart-flutter-sdk-dir flutter)))

(after! flutter
  (when-let ((root (getenv "FLUTTER_ROOT")))
    (setq flutter-sdk-path (file-name-as-directory root))))

;;; ============================================================================
;; GO SETUP SETUP
;;; ============================================================================

(after! go-mode
  (add-hook 'go-mode-hook
            (lambda ()
              (add-hook 'before-save-hook #'lsp-organize-imports t t)
              (add-hook 'before-save-hook #'lsp-format-buffer t t))))

(after! lsp-mode
  (setq lsp-go-analyses
        '((nilness . t)
          (shadow . t)
          (unusedparams . t)
          (unusedwrite . t)
          (useany . t)
          (unusedvariable . t))))

;;; ============================================================================
;; WEB DEVELOPMENT SETUP
;;; ============================================================================

;; (add-hook 'web-mode-hook #'lsp-deferred)
;; (add-hook 'web-mode-hook #'lsp!)
;; (add-hook 'web-mode-hook #'emmet-mode)

;; Emmet remap
(add-hook 'sgml-mode-hook 'emmet-mode) ;; Auto-start on any markup modes
(add-hook 'css-mode-hook  'emmet-mode) ;; enable Emmet's css abbreviation.
(map! :map emmet-mode-keymap
      :n "<C-return>" #'emmet-expand-line)
(setq emmet-expand-jsx-className? t) ;; default nil

(add-to-list 'auto-mode-alist '("\\.astro\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.templ\\'" . web-mode))
(add-to-list 'auto-mode-alist '("\\.svelte\\'" . web-mode))

(set-file-template! "\\.astro$" :trigger "__astro" :mode 'web-mode)
(set-file-template! "\\.templ$" :trigger "__templ" :mode 'web-mode)
(set-file-template! "\\.svelte$" :trigger "__svelte" :mode 'web-mode)

;; TODO
;; Rainbow colors in style section
;; (after! rainbow-mode
;;   (add-hook 'web-mode-hook #'rainbow-mode))

;; TODO
;; lsp-ui - keep it light
;; (after! lsp-ui
;;   (setq lsp-ui-doc-enable t
;;         lsp-ui-doc-position 'at-point
;;         lsp-ui-sideline-enable nil
;;         lsp-ui-sideline-show-code-actions nil))

;;; ============================================================================
;; Svelte
;;; ============================================================================

;; (use-package! lsp-mode
;;   :hook (svelte-mode . lsp)
;;   :config
;;   (setq lsp-svelte-server-command '("svelteserver" "--stdio")))

(use-package! svelte-mode
  :mode "\\.svelte\\'"
  :config
  (setq svelte-basic-offset 2)
  ;; Disable automatic reformatting
  (setq svelte-format-on-save nil)
  ;; Use prettier instead
  (add-hook 'svelte-mode-hook 'prettier-js-mode))

(use-package! prettier-js
  :config
  (setq prettier-js-args
        '("--parser" "svelte"
          "--tab-width" "2"
          "--use-tabs" "true")))

;; (after! (nix-mode lsp-mode)
;;   ;; Formatting
;;   (setq nix-indent-level 2)

;;   ;; Disable nil, use nixd only
;;   (setq lsp-disabled-clients '((nix-mode . nix-nil)))

;;   ;; nixd configuration
;;   (setopt lsp-nix-nixd-server-path "nixd"
;;           lsp-nix-nixd-formatting-command ["nixfmt"]
;;           lsp-nix-nixd-nixpkgs-expr
;;           "import (builtins.getFlake \"/etc/nixos/\").inputs.nixpkgs { }"
;;           lsp-nix-nixd-home-manager-options-expr
;;           "(builtins.getFlake \"/etc/nixos\").homeConfigurations.nekomangini.options")

;;   ;; Ensure LSP starts in nix buffers
;;   (add-hook 'nix-mode-hook #'lsp-deferred)

;;   ;; Local backends for nix buffers
;;   (add-hook 'nix-mode-hook
;;             (lambda ()
;;               (setq-local company-backends
;;                           '((company-capf
;;                              company-keywords
;;                              company-dabbrev-code)
;;                             company-files)))))

(add-to-list 'auto-mode-alist '("\\.kdl\\'" . kdl-mode))
;; kdl-mode calls a function that only newer Emacs versions provide
(unless (fboundp 'treesit-query-valid-p)
  (defun treesit-query-valid-p (language query)
    "Return non-nil if QUERY is valid in LANGUAGE (backport for Emacs 30)."
    (ignore-errors
      (treesit-query-compile language query t)
      t)))

;;; ============================================================================
;; Enable system clipboard
;;; ============================================================================

;; Terminal Emacs clipboard integration - Wayland + X11
;; (unless (display-graphic-p)
;;   ;; Wayland support (Niri)
;;   (when (and (executable-find "wl-paste") (executable-find "wl-copy"))
;;     (defun wl-copy (text)
;;       "Send text to the Wayland clipboard."
;;       (let ((wl-copy-process (make-process :name "wl-copy"
;;                                            :command '("wl-copy")
;;                                            :connection-type 'pipe)))
;;         (process-send-string wl-copy-process text)
;;         (process-send-eof wl-copy-process)))

;;     (defun wl-paste ()
;;       "Return the contents of the Wayland clipboard as a string, or nil."
;;       (let ((wl-paste-output (with-temp-buffer
;;                                (call-process "wl-paste" nil t nil)
;;                                (buffer-string))))
;;         (when (and wl-paste-output (not (string= wl-paste-output "")))
;;           (replace-regexp-in-string "\n\\'" "" wl-paste-output))))

;;     (setq interprogram-paste-function 'wl-paste)
;;     (setq interprogram-cut-function 'wl-copy)
;;     (setq select-enable-clipboard t))

;;   ;; X11 fallback (qtile, i3)
;;   (when (and (not (and (executable-find "wl-paste") (executable-find "wl-copy")))
;;              (executable-find "xclip"))
;;     (defun copy-to-xclip (text &optional push)
;;       (let ((process-connection-type nil))
;;         (start-process "xclip-write" nil "xclip" "-selection" "clipboard")
;;         (process-send-string nil text)
;;         (process-send-eof nil)))

;;     (defun paste-from-xclip ()
;;       (shell-command-to-string "xclip -o -selection clipboard"))

;;     (setq interprogram-cut-function #'copy-to-xclip)
;;     (setq interprogram-paste-function #'paste-from-xclip)))

(after! yasnippet
  (setq yas-snippet-dirs
        (list (expand-file-name "snippets/" doom-user-dir))))

;;Snippets
;; (yas-global-mode 1)
;; (add-hook 'yas-minor-mode-hook (lambda () (yas-activate-extra-mode 'fundamental-mode)))

;;; ============================================================================
;;; Mermaid executable path
;;; ============================================================================

(after! ob-mermaid
  (setq ob-mermaid-cli-path (executable-find "mmdc")))

;;; ============================================================================
;;; Caldav Calendar
;;; ============================================================================
(use-package org-caldav
  :ensure t
  :after org
  :config
  (setq org-caldav-url "http://radicale.home/nekomangini"
      org-caldav-calendar-id "a2c511d9-9eee-f519-3e60-d64191c1dac2"
      org-caldav-inbox "~/notes/calendar-inbox.org"
      org-caldav-files '("~/notes/agenda.org")

      org-caldav-sync-direction 'twoway
      org-caldav-save-directory "~/notes/.org-caldav-sync/"))

(map! :leader
      :desc "Launch org-caldav-sync" "o c" #'org-caldav-sync)

(use-package! xdg-launcher
  :commands (xdg-launcher-run-app))

(defun emacs-run-launcher ()
  "Open a minibuffer-only frame, run the app launcher, then close the frame."
  (interactive)
  (with-selected-frame
      (make-frame '((name . "emacs-run-launcher")
                    (minibuffer . only)
                    (fullscreen . 0) ;; no fullscreen
                    (undecorated . t) ;; remove title bar
                    (internal-border-width . 10)
                    (width . 80)
                    (height . 11)))
    (unwind-protect
        (xdg-launcher-run-app)
      (delete-frame))))

(map! :leader
      :desc "Launch application" "o a" #'xdg-launcher-run-app)

;; Make Emacs ask in its own minibuffer
(setq epg-pinentry-mode 'loopback)

(defun thanos/wtype-text (text)
  "Process TEXT for wtype, handling newlines properly."
  (let* ((has-final-newline (string-match-p "\n$" text))
         (lines (split-string text "\n"))
         (last-idx (1- (length lines))))
    (string-join
     (cl-loop for line in lines
              for i from 0
              collect (cond
                       ;; Last line without final newline
                       ((and (= i last-idx) (not has-final-newline))
                        (format "wtype -s 350 \"%s\""
                                (replace-regexp-in-string "\"" "\\\\\"" line)))
                       ;; Any other line
                       (t
                        (format "wtype -s 350 \"%s\" && wtype -k Return"
                                (replace-regexp-in-string "\"" "\\\\\"" line)))))
     " && ")))

(defun thanos/type ()
  "Launch a temporary frame with a clean buffer for typing."
  (interactive)
  (let ((frame (make-frame '((name . "emacs-float")
                             (fullscreen . 0)
                             (undecorated . t)
                             (width . 90)
                             (height . 25))))
        (buf (get-buffer-create "emacs-float")))
    (select-frame frame)
    (switch-to-buffer buf)
    (erase-buffer)
    (org-mode)
    (setq-local header-line-format
                (format " %s to insert text or %s to cancel."
                        (propertize "C-c C-c" 'face 'help-key-binding)
            (propertize "C-c C-k" 'face 'help-key-binding)))
    (local-set-key (kbd "C-c C-k")
           (lambda () (interactive)
             (kill-new (buffer-string))
             (delete-frame)))
    (local-set-key (kbd "C-c C-c")
           (lambda () (interactive)
             (start-process-shell-command
              "wtype" nil
              (thanos/wtype-text (buffer-string)))
             (delete-frame)))))

(defvar my/search-engines
  '(("Flutter"       . "https://www.google.com/search?q=site:flutter.dev+%s")
    ("Vue.js"        . "https://www.google.com/search?q=site:vuejs.org+%s")
    ("Ecosia"        . "https://www.ecosia.org/search?q=%s")
    ("Arch Manual"   . "https://man.archlinux.org/search?q=%s"))
  "Search engines: name and URL with %s for the encoded query.")

;; Use them in Doom's lookup module (SPC s o / +lookup/online-select)
(dolist (e my/search-engines)
  (unless (assoc (car e) +lookup-provider-url-alist)
    (add-to-list '+lookup-provider-url-alist (list (car e) (cdr e)) t)))

(defun my/tmux--panes ()
  "List of (ID SESSION WINDOW TITLE COMMAND) for every tmux pane."
  (with-temp-buffer
    (when (zerop (call-process
                  "tmux" nil t nil "list-panes" "-a" "-F"
                  "#{pane_id}\t#{session_name}\t#{window_name}\t#{pane_title}\t#{pane_current_command}"))
      (mapcar (lambda (line) (split-string line "\t"))
              (split-string (buffer-string) "\n" t)))))

(defvar-local my/tmux-pane-id nil
  "The tmux pane shown in this buffer.")

(defun my/tmux--fill ()
  "Replace the buffer contents with the pane's full scrollback."
  (let ((inhibit-read-only t))
    (erase-buffer)
    (call-process "tmux" nil t nil "capture-pane" "-p" "-J" "-S" "-"
                  "-t" my/tmux-pane-id)
    (goto-char (point-max))))

(defun my/tmux-show (id label)
  "Show pane ID in a read-only buffer named after LABEL.  Press g to refresh."
  (let ((buf (get-buffer-create (format "*tmux %s*" label))))
    (with-current-buffer buf
      (special-mode)
      (setq my/tmux-pane-id id)
      (setq-local revert-buffer-function (lambda (&rest _) (my/tmux--fill)))
      (my/tmux--fill))
    (pop-to-buffer buf)))

(defun my/tmux-capture-pane ()
  "Pick any tmux pane and show its scrollback."
  (interactive)
  (let* ((panes (my/tmux--panes))
         (alist (mapcar (lambda (p)
                          (cons (format "%s:%s [%s] %s" (nth 1 p) (nth 2 p) (nth 3 p) (nth 4 p))
                                (car p)))
                        panes))
         (choice (completing-read "tmux pane: " alist nil t)))
    (my/tmux-show (cdr (assoc choice alist)) choice)))

(defun my/tmux-capture-named (session name)
  "Show the pane in SESSION whose window name or pane title is NAME."
  (interactive "sSession: \nsWindow or pane name: ")
  (let ((hit (cl-find-if (lambda (p)
                           (and (string= (nth 1 p) session)
                                (or (string= (nth 2 p) name) (string= (nth 3 p) name))))
                         (my/tmux--panes))))
    (if hit
        (my/tmux-show (car hit) (format "%s:%s" session name))
      (user-error "No pane named %s in session %s" name session))))

(map! :leader
      :desc "tmux: pick pane"        "o x" #'my/tmux-capture-pane
      :desc "tmux: dotfiles console" "o X" (cmd! (my/tmux-capture-named "dotfiles" "console")))

(map! :after centaur-tabs
      :n "[ n" #'centaur-tabs-backward
      :n "] n" #'centaur-tabs-forward)

(defvar my/popup-frame-names nil "Popup frames shown through mango named scratchpads.")
(defvar my/reserved-frame-names nil "Frames that are never the main frame.")

;; setq (not defvar's value) so that reloading the config updates a running daemon
(setq my/popup-frame-names '("emacs-agenda" "emacs-media")
      my/reserved-frame-names (append '("emacs-term" "doom-capture"
                                        "emacs-run-launcher" "emacs-float")
                                      my/popup-frame-names))

(defun my/frame-named (name)
  (seq-find (lambda (f) (equal (frame-parameter f 'name) name)) (frame-list)))

(defun my/main-frame ()
  "The frame that shell scripts should act on."
  (or (my/frame-named "emacs-main")
      (seq-find (lambda (f)
                  (and (display-graphic-p f)
                       (not (frame-parameter f 'parent-frame))
                       (not (member (frame-parameter f 'name) my/reserved-frame-names))))
                (frame-list))
      (selected-frame)))

(defun my/main-dir ()
  "Directory of the buffer shown in the main frame."
  (buffer-local-value 'default-directory
                      (window-buffer (frame-selected-window (my/main-frame)))))

;; Strip kitty's shell-integration env if the daemon inherited it from a kitty window.
;; Harmless once the daemon starts cleanly, so delete this after that.
(when-let ((dirs (getenv "XDG_DATA_DIRS")))
  (setenv "XDG_DATA_DIRS"
          (string-join
           (seq-remove (lambda (d) (string-match-p "kitty.*shell-integration" d))
                       (split-string dirs ":" t))
           ":")))
(dolist (e (seq-filter (lambda (e) (string-prefix-p "KITTY_" e)) process-environment))
  (setenv (car (split-string e "=")) nil))

;; (setq server-raise-frame nil)  ; uncomment if Emacs keeps pulling focus on its own

(after! vterm
  (setq vterm-environment '("TERM=xterm-256color")
        vterm-max-scrollback 20000
        vterm-buffer-name-string "vterm %s"))

(set-language-environment "UTF-8")
(set-default-coding-systems 'utf-8)
(custom-set-faces!
  '(vterm :family "Geistmono Nerd Font"))

(defvar-local my/vterm-name nil
  "Logical name of a named vterm buffer. Lookup uses this tag, not the buffer name.")

(defun my/vterm--find (name)
  (seq-find (lambda (b) (equal (buffer-local-value 'my/vterm-name b) name))
            (buffer-list)))

(defun my/vterm (name &optional dir cmd)
  "Jump to the vterm called NAME, creating it in DIR (running CMD) if needed."
  (require 'vterm)
  (let ((buf (my/vterm--find name)))
    (if (buffer-live-p buf)
        (pop-to-buffer-same-window buf)
      (let ((default-directory (expand-file-name (or dir default-directory)))
            (new (generate-new-buffer-name (format "vterm %s" name))))
        (vterm new)
        (with-current-buffer (get-buffer new)
          (setq-local my/vterm-name name)
          (when cmd (vterm-send-string (concat cmd "\n"))))))))

(defun my/vterm--persist (name)
  "Wrap the session in abduco, when installed, so it outlives Emacs."
  (when (executable-find "abduco")
    (format "abduco -A %s $SHELL" name)))

(defun my/vterm-sys ()
  "System work: rebuilds, in the nix repo."
  (interactive)
  (my/vterm "sys" "~/nix-server" (my/vterm--persist "sys")))

(defvar my/rebuild-command "nh os switch . 2>&1 | tee /tmp/rebuild.log"
  "Rebuild command; the log survives an abduco detach.")

(defun my/vterm-rebuild ()
  "Run the rebuild in the sys vterm."
  (interactive)
  (my/vterm-sys)
  (vterm-send-string (concat my/rebuild-command "\n")))

(defun my/vterm-logs ()
  (interactive)
  (my/vterm "logs" "~" "journalctl -f -n 200"))

(defun my/vterm-dev ()
  "One dev vterm per project, at the project root."
  (interactive)
  (let ((root (or (projectile-project-root) default-directory)))
    (my/vterm (concat "dev:" (file-name-nondirectory (directory-file-name root)))
              root)))

(defun my/vterm-switch ()
  "Pick among open vterm buffers."
  (interactive)
  (let ((names (mapcar #'buffer-name
                       (seq-filter (lambda (b)
                                     (eq (buffer-local-value 'major-mode b) 'vterm-mode))
                                   (buffer-list)))))
    (if names
        (pop-to-buffer-same-window (completing-read "vterm: " names nil t))
      (user-error "No vterm buffers"))))

(defun my/vterm-here ()
  "New vterm in the current buffer's directory."
  (interactive)
  (require 'vterm)
  (vterm (generate-new-buffer-name "*vterm*")))

(defalias 'my-open-vterm-at-point #'my/vterm-here)

(defun my/vterm-in-frame ()
  "Make the selected frame a lone vterm, starting where the main frame is working."
  (interactive)
  (require 'vterm)
  (let ((default-directory (my/main-dir)))
    (vterm (generate-new-buffer-name "*vterm*")))
  (delete-other-windows))

(defun my/new-frame-with-vterm ()
  "Focus the terminal frame, creating it only if it does not exist."
  (interactive)
  (if-let ((f (my/frame-named "emacs-term")))
      (select-frame-set-input-focus f)
    (let ((frame (make-frame '((name . "emacs-term")))))
      (select-frame-set-input-focus frame)
      (with-selected-frame frame (my/vterm-in-frame)))))

;; Doom gives every new frame its own "#N" workspace. Popup frames reuse a
;; named workspace instead, so skip Doom's per-frame association for them.
(defun my/skip-popup-workspace-a (fn frame &rest args)
  (unless (member (frame-parameter frame 'name) my/popup-frame-names)
    (apply fn frame args)))

(after! persp-mode
  (when (fboundp '+workspaces-associate-frame-fn)
    (advice-add '+workspaces-associate-frame-fn :around #'my/skip-popup-workspace-a)))

(defun my/popup-close-on-quit ()
  "Make `q' (quit-window) delete this popup's frame."
  (set-window-dedicated-p (selected-window) t))

(defun my/popup-workspace (name)
  "Use the workspace NAME for this popup frame, creating it only when missing."
  (when (and (fboundp '+workspace-switch) (bound-and-true-p persp-mode))
    (+workspace-switch name t)))

(defun my/popup-agenda ()
  (my/popup-workspace "agenda")
  (let ((org-agenda-window-setup 'current-window))
    (org-agenda nil "a"))
  (delete-other-windows)
  (my/popup-close-on-quit))

(defun my/popup-file (file &optional workspace)
  "Open FILE alone in this popup frame, in WORKSPACE if given."
  (when workspace (my/popup-workspace workspace))
  (find-file (expand-file-name file))
  (delete-other-windows))

(defun my/open-dir (&optional dir)
  "Open DIR in the main frame with dirvish, or dired if dirvish is missing."
  (let ((dir (expand-file-name (or dir default-directory))))
    (with-selected-frame (my/main-frame)
      (if (fboundp 'dirvish) (dirvish dir) (dired dir)))))

(map! :leader
      (:prefix ("v" . "vterm")
       :desc "new here"   "v" #'my/vterm-here
       :desc "term frame" "f" #'my/new-frame-with-vterm
       :desc "switch"     "b" #'my/vterm-switch
       :desc "sys"        "s" #'my/vterm-sys
       :desc "rebuild"    "r" #'my/vterm-rebuild
       :desc "logs"       "l" #'my/vterm-logs
       :desc "dev"        "d" #'my/vterm-dev))

;; name, folder, commit-message prefix
;; Where the dev repos live on this machine
(defconst my-dev-dir
  (if (file-directory-p "/mnt/D/dev/")
      "/mnt/D/dev/"
    "~/dev/"))   ; change to wherever the repos live on roxy

;; name, folder, commit-message prefix
;; Repos whose folder doesn't exist on this machine are dropped from the menu.
(defconst my-sync-repos
  (seq-filter
   (lambda (repo) (file-directory-p (nth 1 repo)))
   `(("notes"     "~/notes/"                                             "update notes")
     ("blog"      ,(concat my-dev-dir "02-areas/nekomangini.github.io/") "update blog")
     ("nekopaper" ,(concat my-dev-dir "02-areas/nekopaper/")             "chore: update wallpaper"))))

(defun my-sync--git (&rest args)
  "Run git with ARGS. Output goes to *sync-log*. Return the exit code."
  (apply #'call-process "git" nil "*sync-log*" t args))

(defun my-sync--git! (&rest args)
  "Like `my-sync--git', but signal an error if git fails."
  (unless (zerop (apply #'my-sync--git args))
    (user-error "git %s failed (see *sync-log*)" (string-join args " "))))

(defun my-sync-manager (name)
  "Pull, commit and push the repo called NAME."
  (interactive
   (progn
     (unless my-sync-repos
       (user-error "No sync repos found on this machine"))
     (list (completing-read "Sync repo: " my-sync-repos nil t))))
  (let* ((repo (cdr (assoc name my-sync-repos)))
         (default-directory (car repo))
         (msg (format "%s %s" (cadr repo) (format-time-string "%m-%d-%Y"))))
    (my-sync--git! "pull")

    ;; nekopaper needs its JSON regenerated first
    (when (equal name "nekopaper")
      (unless (zerop (call-process "python" nil "*sync-log*" t "make_json.py"))
        (user-error "make_json.py failed (see *sync-log*)"))
      (when (file-exists-p "wallpapers.json")
        (rename-file "wallpapers.json" "public/wallpapers.json" t)))

    (my-sync--git! "add" ".")
    ;; `git diff --cached --quiet' exits 0 when nothing is staged
    (if (zerop (my-sync--git "diff" "--cached" "--quiet"))
        (message "No changes in %s" name)
      (my-sync--git! "commit" "-m" msg)
      (my-sync--git! "push")
      (message "Synced %s" name))))

(map! :leader
      :desc "Sync repos" "o s" #'my-sync-manager)

;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;; Remove warning
;; (setq warning-minimum-level :error)
