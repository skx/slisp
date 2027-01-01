;; echo.lisp - TCP echo-server
;;
;; Binds to a socket, accepts connections, and echos the incoming data back out.
;;
;; This shows how networking code can be written using slisp and syscalls, even
;; though it is not pleasant.
;;
;; The code works in both inception and slisp.
;;

(defconst SYS_read        0)
(defconst SYS_write       1)
(defconst SYS_close       3)

(defconst SYS_socket     41)
(defconst SYS_accept     43)
(defconst SYS_bind       49)
(defconst SYS_listen     50)
(defconst SYS_setsockopt 54)

(defconst AF_INET         2)
(defconst SOCK_STREAM     1)

(defconst SOL_SOCKET      1)
(defconst SO_REUSEADDR    2)


(defvar port 8080)


(defun main (args)

  ; ------------------------------------------------------------
  ; socket(AF_INET, SOCK_STREAM, 0)
  ; ------------------------------------------------------------

  (let ((server
         (syscall SYS_socket
                  AF_INET
                  SOCK_STREAM
                  0)))

    (println "socket = " server)


    ; ------------------------------------------------------------
    ; setsockopt(server, SOL_SOCKET, SO_REUSEADDR, &one, 4)
    ; ------------------------------------------------------------

    (let ((one (alloc 4)))

      (strat! one 0 1)
      (strat! one 1 0)
      (strat! one 2 0)
      (strat! one 3 0)

      (println "setsockopt = "
               (syscall SYS_setsockopt
                        server
                        SOL_SOCKET
                        SO_REUSEADDR
                        one
                        4)))

    ; ------------------------------------------------------------
    ; sockaddr_in
    ;
    ;   family = AF_INET
    ;   port   = 8080
    ;   addr   = 0.0.0.0
    ;
    ; ------------------------------------------------------------
    (let ((addr (alloc 16)))

      ; sin_family = AF_INET (little-endian: 02 00)
      (strat! addr 0 2)
      (strat! addr 1 0)

      ; sin_port = port (network byte order)
      (strat! addr 2 (/ port 256))
      (strat! addr 3 (% port 256))

      ; sin_addr = INADDR_ANY (0.0.0.0)
      (strat! addr 4 0)
      (strat! addr 5 0)
      (strat! addr 6 0)
      (strat! addr 7 0)

      ; sin_zero (8 bytes of padding)
      (strat! addr 8 0)
      (strat! addr 9 0)
      (strat! addr 10 0)
      (strat! addr 11 0)
      (strat! addr 12 0)
      (strat! addr 13 0)
      (strat! addr 14 0)
      (strat! addr 15 0)

      (println "bind = "
               (syscall SYS_bind
                        server
                        addr
                        16)))

    ; ------------------------------------------------------------
    ; listen(server, 5)
    ; ------------------------------------------------------------

    (println "listen = "
             (syscall SYS_listen
                      server
                      5))

    (println "Listening on port " port "...")


    ; ============================================================
    ; Accept clients forever
    ; ============================================================

    (while 1

      (let ((client
             (syscall SYS_accept
                      server
                      0
                      0)))

        (println "client = " client)


        ; --------------------------------------------------------
        ; Echo this client until it disconnects
        ; --------------------------------------------------------

        (let ((buf
               "                                                                                "))

          (let ((n
                 (syscall SYS_read
                          client
                          buf
                          80)))

            (while (> n 0)

              (println "read = " n)

              ; Echo what we received.
              (syscall SYS_write
                       client
                       buf
                       n)

              ; Wait for more data.
              (set! n
                    (syscall SYS_read
                             client
                             buf
                             80)))))


        ; --------------------------------------------------------
        ; Client disconnected
        ; --------------------------------------------------------

        (println "client disconnected")

        (syscall SYS_close client)))))
