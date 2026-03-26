;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!
(require 'elcord)
(elcord-mode)
;; TODO
;; Python Venv setup (REPL)
;;
;;
;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbol
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

(after! latex
  (setq +latex-viewers '(pdf-tools))
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer))
(after! pdf-view
  (add-hook 'pdf-view-mode-hook #'auto-revert-mode))
(after! tex
  (setq TeX-view-program-selection '((output-pdf "PDF Tools")))
  (setq TeX-view-program-list '(("PDF Tools" TeX-pdf-tools-sync-view)))
  (setq TeX-source-correlate-start-server t))
;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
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
;; latex previewer

;; Open .ipynb files in VSCode instead of Emacs
;; (defun my/open-ipynb-in-vscode ()
;;   (when (and buffer-file-name
;;              (string-match "\\.ipynb\\'" buffer-file-name))
;;     (let* ((root (doom-project-root))
;;            (file buffer-file-name))
;;       (if root
;;           (start-process "vscode-ipynb" nil "code" "-r" root "-g" file)
;;         (start-process "vscode-ipynb" nil "code" "-r" file)))
;;     (kill-buffer)))

;; (add-hook 'find-file-hook #'my/open-ipynb-in-vscode)

(defun my/open-project-in-vscode ()
  "Open current project root in VSCode."
  (interactive)
  (let ((root (doom-project-root)))
    (if root
        (start-process "vscode-project" nil "code" root)
      (message "Not inside a project."))))

;; Optional keybinding: SPC o v
(map! :leader
      :desc "Open project in VSCode"
      "o v" #'my/open-project-in-vscode)

(defun my/activate-venv-in-vterm ()
  "Automatically activate .venv in project root for vterm."
  (let* ((root (doom-project-root))
         (venv (when root
                 (expand-file-name ".venv/bin/activate.fish" root))))
    (when (and venv (file-exists-p venv))
      (vterm-send-string
       (format "source %s"
               (shell-quote-argument venv)))
      (vterm-send-return))))

(add-hook 'vterm-mode-hook #'my/activate-venv-in-vterm)

;;; Clean Python + .venv Setup (No direnv)

(after! python
  ;; Always use standard python REPL
  (setq python-shell-interpreter "python"
        python-shell-interpreter-args "-i"
        python-shell-completion-native-enable t))
;;; Python REPL + .venv + LSP
(after! python
  ;; Auto-detect project .venv
  (defun my/python-use-project-venv ()
    "Use project-local .venv if it exists."
    (when-let* ((root (doom-project-root))
                (venv (expand-file-name ".venv" root))
                (python (expand-file-name "bin/python" venv)))
      (when (file-exists-p python)
        (setq-local python-shell-interpreter python)
        (setq-local lsp-pyright-venv-path venv))))

  (add-hook 'python-mode-hook #'my/python-use-project-venv)

  ;; Start LSP only if lsp-mode is available
  (when (fboundp 'lsp)
    (add-hook 'python-mode-hook #'lsp)))

;; Optional: auto-format
;; (add-hook 'python-mode-hook #'format-all-mode)
(after! ein
  ;; Render images inline in the notebook
  (setq ein:output-area-inlined-images t)
  ;; Don't try to open images externally
  (setq ein:display-image t))
