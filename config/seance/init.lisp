;;;; init.lisp — your configuration. It's loaded when the terminal starts, and
;;;; again when you press Cmd-R.
;;;;
;;;; It's in the terminal's own package, so every function and variable in src/
;;;; is here to call, change or replace. Keys are written like in Emacs, and s-
;;;; is Cmd: "s-o" is Cmd-O, "s-j l" is Cmd-J and then L.

(in-package :seance)

;;; Plugins

(use-plugin :which-key)
(use-plugin :ghostty-themes)

;;; Settings

(setf *columns* 120)
(setf *lines* 32)
(setf *font* "MonaspiceKr Nerd Font Mono")
(setf *font-size* 20)
(use-theme :doom-one)

;;; A command of your own: find the last web address on screen and open it.

(defcommand open-link ()
  "Open the last web address on the screen."
  (let* ((words (split-words (substitute #\Space #\Newline (screen-text))))
         (link (find-if (lambda (word)
                          (or (eql 0 (search "https://" word)) (eql 0 (search "http://" word))))
                        words :from-end t)))
    (cond (link (sb-ext:run-program "/usr/bin/open" (list link) :wait nil)
                (message "Opening ~A" link))
          (t (message "There's no web address on screen")))))

(define-key *global-map* "s-o" 'open-link)

;;; A key that types something for you.

(defcommand list-files ()
  "Run ls -la."
  (send-string (format nil "ls -la~%")))

(define-key *global-map* "s-j l" 'list-files)

;;; Things to try. Remove the #| and |# around one, then press Cmd-R.

#|
;; Replace a function of the terminal: a clock in the bottom bar.
(defun mode-line ()
  (multiple-value-bind (second minute hour) (get-decoded-time)
    (format nil "~2,'0D:~2,'0D:~2,'0D   ~A" hour minute second
            (terminal-title *terminal*))))
|#

#|
;; Wrap a function instead of replacing it: a cursor that breathes.
;; (unadvise 'draw-cursor 'breathe) takes it off again.
(advise 'draw-cursor 'breathe
        (lambda (original)
          (let ((*cursor-color* (mix *cursor-color* *background*
                                     (* 0.4 (+ 1 (sin (* 4 (now))))))))
            (funcall original))))
|#

#|
;; Draw on top of every frame: a line under the row the cursor is on.
(defun underline-current-row ()
  (when (terminal-cursor *terminal*)
    (draw-rectangle 0 (row-y (1+ (second (terminal-cursor *terminal*)))) (window-width) 1
                    *cursor-color* 120)))
(add-hook *frame-hook* 'underline-current-row)
|#

(define-prefix *leader-map* "g" "Git")
(define-keys *leader-map*
  "g g" (send-string (format nil "git status~%")) :description "Git status"
  "g l l" (send-string (format nil "git log --oneline --all~%")) :description "Git log"
  "g l g" (send-string (format nil "git log --oneline --graph --all~%")) :description "Git log graph")
