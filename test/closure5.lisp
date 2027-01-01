
(defun call-then-show (str)
  "Return a lambda which calls the given function, then uses a captured variable."
  (lambda (fn)
    (fn 1)
    (println "after call: " str)))

(defun gc-then-show (str)
  "Return a lambda which forces GC to run, then uses a captured variable."
  (lambda (x)
    (sys-gc)
    (list (strcat "ju" "nk") (strcat "ju" "nk"))
    (sys-gc)
    (list (strcat "ju" "nk") (strcat "ju" "nk"))
    (println "after gc: " str)))

(defun other (str)
  (lambda (x) (+ x 1)))

(defun main (args)
  ((call-then-show (strcat "he" "llo")) (other "WRONG"))
  ((gc-then-show (strcat "wor" "ld")) 1))
