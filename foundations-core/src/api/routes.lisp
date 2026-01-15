(defpackage :foundations.api.routes
  (:use :cl :ningle)
  (:import-from :com.inuoe.jzon #:parse #:stringify)
  (:import-from :foundations.core.entropy
                #:calculate-shannon-entropy
                #:calculate-shannon-entropy
                #:calculate-markov-entropy
                #:calculate-kl-divergence)
  (:export #:*app*))
(in-package :foundations.api.routes)

(defvar *app* (make-instance 'ningle:<app>))

(defun extract-param (key data)
  "Recupera valor de hash-table ou alist de forma segura."
  (cond
    ((hash-table-p data) (gethash key data))
    ((listp data) (cdr (assoc key data :test #'equal)))
    (t nil)))

(setf (ningle:route *app* "/api/science/entropy" :method :POST)
      (lambda (params)
        (handler-case
            (let* (;; Garante que lemos o body corretamente, independente do servidor
                   (payload (if (stringp params)
                                (com.inuoe.jzon:parse params)
                                ;; Se params for vazio/nil, tenta ler do stream (caso clack/woo bruto)
                                ;; Por segurança no scaffold, assumimos que Ningle passou string ou alist.
                                params))
                   ;; Extração segura (Suporta Hash-Table ou Alist do Ningle)
                   (text (extract-param "text" payload))
                   (order (extract-param "order" payload)))

              (unless (and text order)
                (error "Missing 'text' or 'order' fields in JSON."))

              ;; Lógica de Negócio
              (let ((shannon (calculate-shannon-entropy text))
                    (markov-res (calculate-markov-entropy text order)))
                
                ;; Retorno JSON 200 OK
                (let ((response-data (make-hash-table :test 'equal)))
                  (setf (gethash "shannon" response-data) shannon)
                  (setf (gethash "markov" response-data) (getf markov-res :entropy))
                  (setf (gethash "vocab_size" response-data) (hash-table-count (getf markov-res :transition-matrix)))

                  `(200 (:content-type "application/json")
                        (,(com.inuoe.jzon:stringify response-data))))))
          
          ;; Handler de Erro Global (500)
          (error (c)
            `(500 (:content-type "application/json")
                  (,(com.inuoe.jzon:stringify 
                     (list :|error| (princ-to-string c)))))))))

(setf (ningle:route *app* "/api/science/divergence" :method :POST)
      (lambda (params)
        (handler-case
            (let* ((payload (if (stringp params) (com.inuoe.jzon:parse params) params))
                   (text-p (extract-param "text_p" payload))
                   (text-q (extract-param "text_q" payload)))
              
              (unless (and text-p text-q)
                (error "Missing 'text_p' or 'text_q' fields."))

              (let ((kl-value (calculate-kl-divergence text-p text-q))
                    (response (make-hash-table :test 'equal)))
                
                (setf (gethash "kl_divergence" response) kl-value)
                (setf (gethash "metric" response) "bits")
                (setf (gethash "interpretation" response) 
                      "Information lost when approximating P with Q")
                
                `(200 (:content-type "application/json")
                      (,(com.inuoe.jzon:stringify response)))))
          (error (c)
            `(500 (:content-type "application/json")
                  (,(com.inuoe.jzon:stringify 
                     (let ((err (make-hash-table :test 'equal)))
                       (setf (gethash "error" err) (princ-to-string c))
                       err))))))))
