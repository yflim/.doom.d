;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Yee Fay Lim"
      user-mail-address "yeefay.lim@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
;; (setq doom-font (font-spec :family "monospace" :size 12 :weight 'semi-light)
;;       doom-variable-pitch-font (font-spec :family "sans" :size 13))
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept.
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
;; (setq org-directory "~/org/")

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq! display-line-numbers-type t)
(global-display-line-numbers-mode 1)

(custom-set-faces!
  '(line-number :foreground "#7c8590"))

;; For Mac OS German keyboard
(setq! mac-right-option-modifier 'none)

;; Enable windmove for easy window navigation
(use-package! windmove
  :config
  (windmove-default-keybindings))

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

;; Here are some additional functions/macros that could help you configure Doom:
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

;; Restore old substitution behaviour on s
(remove-hook 'doom-first-input-hook #'evil-snipe-mode)

;; Maximize Emacs on startup
(add-to-list 'initial-frame-alist '(fullscreen . maximized))

;; Specify directories for Projectile to check for projects on startup
(setq! projectile-project-search-path '("~/code/"))

;; Case-sensitive searches as global default
(setq-default case-fold-search nil)

;; Because evil-search mode ignores or smart search (or evil-ex-search-case?) overrides case-fold-search
(setq! evil-ex-search-case 'sensitive)

(setq! org-src-preserve-indentation nil)
(setq! org-edit-src-content-indentation 0)

;; Unbind M-. in evil-normal-state-map
(define-key evil-normal-state-map (kbd "M-.") nil)

;; Sigh
(setq! comint-process-echoes t)


;;;; Markdown

;; Enable org-mode Markdown export backend
(after! org (add-to-list 'org-export-backends 'md))


;;;; Python

;; The only sane solution I could find to work with the complementary poison
;; to snake oil that is virtual envs
;;
;; TODO Replace this (auto-virtualenvwrapper) with envrc, then remove this and
;; its line in packages.el.
;; - Why: this switches the venv for all of Emacs, and keeps the last one active
;;   in projects without one (unless `auto-virtualenvwrapper-auto-deactivate').
;;   envrc keeps each project's environment separate, and handles other
;;   environment variables too.
;; - What this provides:
;;   - `python-shell-virtualenv-root' (via its old name, ...-path): starts Python
;;     shells in the venv. Not needed if the venv comes first on `exec-path',
;;     which activating it in .envrc does.
;;   - `gud-pdb-command-name' to "python -m pdb": set it by hand if M-x pdb
;;     needs it.
;; - First, for every project with a virtual env:
;;   1. Put these lines in its .envrc:
;;        export VIRTUAL_ENV="$PWD/<venv-folder-name>"
;;        PATH_add "$VIRTUAL_ENV/bin"
;;   2. Run `direnv allow' there. Repeat after every edit to it.
(use-package! auto-virtualenvwrapper
  :hook ((python-mode . auto-virtualenvwrapper-activate)
         (window-configuration-change-hook . auto-virtualenvwrapper-activate)
         (focus-in-hook . auto-virtualenvwrapper-activate)))

;; Sigh: copying and pasting an entire definition and more, just to change a part of :command
(flycheck-def-config-file-var flycheck-python-ruff-config python-ruff
                              '("pyproject.toml" "ruff.toml" ".ruff.toml"))

(flycheck-define-checker python-ruff
  "A Python syntax and style checker using the ruff.
To override the path to the ruff executable, set
`flycheck-python-ruff-executable'.

See URL `https://beta.ruff.rs/docs/'."
  :command ("ruff"
            "check"
            (config-file "--config" flycheck-python-ruff-config)
            "--output-format=concise"
            "--stdin-filename" (eval (or buffer-file-name "stdin"))
            "-")
  :standard-input t
  :error-filter (lambda (errors)
                  (let ((errors (flycheck-sanitize-errors errors)))
                    (seq-map #'flycheck-flake8-fix-error-level errors)))
  :error-patterns
  ((warning line-start
            (file-name) ":" line ":" (optional column ":") " "
            (id (one-or-more (any alpha)) (one-or-more digit)) " "
            (message (one-or-more not-newline))
            line-end))
  :modes (python-mode python-ts-mode)
  :next-checkers ((warning . python-mypy)))

(defun python-flycheck-setup ()
  (progn
    (flycheck-select-checker 'python-ruff)
    (flycheck-add-next-checker 'python-ruff 'python-mypy)
    ))
(after! flycheck
  (add-to-list 'flycheck-checkers 'python-ruff)
  (add-hook 'python-mode-local-vars-hook #'python-flycheck-setup 'append)
  )

;; bathing in snake oil
(use-package! eglot
  :ensure t
  :defer t
  :hook ((python-mode . eglot-ensure)
         (python-mode . hs-minor-mode)
         (python-mode . (lambda () (set-fill-column 88))))
  :config
  (setq-default eglot-workspace-configuration
                '((:pylsp . (:configurationSources ["yapf"]
                             :plugins (:flake8 (:enabled :json-false
                                                :maxLineLength 88)
                                       :isort (:enabled t)
                                       :ruff (:enabled t
                                              :lineLength 88)
                                       :yapf (:enabled t)))))))

;; uncomment if ever needed again for sane Python code block indentation
(setq! python-indent-guess-indent-offset-verbose t)
(setq! tab-width 4)
(setq! python-indent-offset 4)

(use-package envrc
  :ensure t
  :config
  (envrc-global-mode))

(defun org-insert-python-block ()
  "Insert a Python code block header with session and output graphics options."
  (interactive)
  (insert "#+BEGIN_SRC python :session\n")
  (insert "#+END_SRC\n")
  (previous-line 1))  ;; Move cursor to the newly inserted block

(defun org-insert-python-block-with-results ()
  (interactive)
  (insert "#+BEGIN_SRC python :session :results file\n")
  (insert "#+END_SRC\n")
  (previous-line 1))  ;; Move cursor to the newly inserted block

(defun org-insert-python-block-with-name ()
  "Insert a Python code block header with session and output graphics options."
  (interactive)
  (insert "#+BEGIN_SRC python :session py\n")
  (insert "#+END_SRC\n")
  (previous-line 1))  ;; Move cursor to the newly inserted block

(map! :leader
      :desc "Insert Python code block"
      "i p" #'org-insert-python-block
      :desc "Insert Python code block with results"
      "i P" #'org-insert-python-block-with-results)

;(after! org
;  (require 'org-tempo)
;  (setq org-structure-template-alist
;        (append org-structure-template-alist
;                '(("py" . "src python :session")
;                  ("pyr" . "src python :session :results output")
;                  ("pyn" . "src python :session py")
;                  ("pynr" . "src python :session py :results output")))))


;;;; Org-babel

(setq! org-babel-default-header-args:python
       '((:session . "default")
         (:dir . (lambda () (file-name-directory buffer-file-name)))))

(setenv "PATH" (concat (getenv "PATH") "/Library/TeX/texbin"))
(setq! exec-path (append exec-path '("/Library/TeX/texbin")))

(setq! org-export-use-babel t)
(setq! org-babel-default-header-args
       '((:session . "none")
         (:results . "replace")
         (:exports . "both")))

(use-package! claude-code
  :bind-keymap ("C-c c" . claude-code-command-map)
  :bind (:repeat-map my-claude-code-map ("M" . claude-code-cycle-mode))
  :config
  (add-hook 'claude-code-process-environment-functions #'monet-start-server-function)
  (monet-mode 1)
  (claude-code-mode))
(setq! claude-code-terminal-backend 'vterm)
;; Because Steve Molitor can't get basic logic straight
(setq! claude-code-program "~/.local/bin/claude")
;; Default t ignores height-only window changes, so the chat stays stuck at
;; the height it started with (e.g. half the frame after a split).
;; Also should be added to shell profile (for direct usage in terminal)
(setenv "CLAUDE_CODE_DISABLE_ALTERNATE_SCREEN" "1")
(setq claude-code-optimize-window-resize nil)
