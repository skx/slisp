;;
;; The string returned by fread must be exactly as long as the file, with no
;; trailing garbage, regardless of how the size is rounded by the allocator.
;;

(defun check (path size)
  (let ((text (substr "0123456789012345678901234567890123456789" 0 size))
        (out  (fopen path "w"))
        (res  (fwrite out text size))
        (ign  (fclose out)))
    (sys-gc)
    (alloc 4096)
    (sys-gc)
    (alloc 4096)
    (sys-gc)
    (let ((in   (fopen path "r"))
          (data (fread in))
          (ign2 (fclose in)))
      (if (not (= data text))
          (println "mismatch for size " size ": " data)))))

(defun main (args)
  (let ((path (strcat "/tmp/slisp-fread." (random_string 8)))
        (size 1))
    (while (<= size 40)
      (check path size)
      (set! size (+ size 1)))
    (unlink path)
    (println "done")))
