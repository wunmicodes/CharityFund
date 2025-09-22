;; CharityFund - A Registry for Audited Charitable Organizations
;; Built for Stacks Blockchain in Clarity

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_CHARITY_NOT_FOUND (err u101))
(define-constant ERR_CHARITY_ALREADY_EXISTS (err u102))
(define-constant ERR_INSUFFICIENT_FUNDS (err u103))
(define-constant ERR_INVALID_AMOUNT (err u104))
(define-constant ERR_CHARITY_NOT_ACTIVE (err u105))

;; Data Variables
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-charities uint u0)
(define-data-var total-donations uint u0)

;; Data Maps
(define-map charities 
  { charity-id: uint }
  {
    name: (string-utf8 100),
    description: (string-utf8 500),
    wallet-address: principal,
    is-active: bool,
    is-audited: bool,
    total-received: uint,
    registration-block: uint,
    auditor: (optional principal)
  }
)

(define-map charity-by-address 
  principal 
  uint
)

(define-map donations
  { donation-id: uint }
  {
    donor: principal,
    charity-id: uint,
    amount: uint,
    donation-block: uint,
    message: (optional (string-utf8 200))
  }
)

(define-map user-donations
  { user: principal, charity-id: uint }
  uint
)

;; Private Functions
(define-private (is-contract-owner)
  (is-eq tx-sender (var-get contract-owner))
)

;; Read-only Functions
(define-read-only (get-charity (charity-id uint))
  (map-get? charities { charity-id: charity-id })
)

(define-read-only (get-charity-by-address (wallet principal))
  (match (map-get? charity-by-address wallet)
    charity-id (get-charity charity-id)
    none
  )
)

(define-read-only (get-donation (donation-id uint))
  (map-get? donations { donation-id: donation-id })
)

(define-read-only (get-user-total-donations (user principal) (charity-id uint))
  (default-to u0 (map-get? user-donations { user: user, charity-id: charity-id }))
)

(define-read-only (get-contract-stats)
  {
    total-charities: (var-get total-charities),
    total-donations: (var-get total-donations),
    contract-owner: (var-get contract-owner)
  }
)

(define-read-only (is-charity-audited (charity-id uint))
  (match (get-charity charity-id)
    charity (get is-audited charity)
    false
  )
)

(define-read-only (is-charity-active (charity-id uint))
  (match (get-charity charity-id)
    charity (get is-active charity)
    false
  )
)

;; Public Functions

;; Register a new charity (only contract owner can register initially)
(define-public (register-charity 
  (name (string-utf8 100))
  (description (string-utf8 500))
  (wallet-address principal))
  (let
    (
      (new-charity-id (+ (var-get total-charities) u1))
    )
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? charity-by-address wallet-address)) ERR_CHARITY_ALREADY_EXISTS)
    
    ;; Create charity record
    (map-set charities
      { charity-id: new-charity-id }
      {
        name: name,
        description: description,
        wallet-address: wallet-address,
        is-active: true,
        is-audited: false,
        total-received: u0,
        registration-block: stacks-block-height,
        auditor: none
      }
    )
    
    ;; Create address mapping
    (map-set charity-by-address wallet-address new-charity-id)
    
    ;; Update total count
    (var-set total-charities new-charity-id)
    
    (ok new-charity-id)
  )
)

;; Audit a charity (only contract owner can audit)
(define-public (audit-charity (charity-id uint) (auditor principal))
  (let
    (
      (charity (unwrap! (get-charity charity-id) ERR_CHARITY_NOT_FOUND))
    )
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (map-set charities
      { charity-id: charity-id }
      (merge charity { is-audited: true, auditor: (some auditor) })
    )
    
    (ok true)
  )
)

;; Toggle charity active status (only contract owner)
(define-public (toggle-charity-status (charity-id uint))
  (let
    (
      (charity (unwrap! (get-charity charity-id) ERR_CHARITY_NOT_FOUND))
      (current-status (get is-active charity))
    )
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    
    (map-set charities
      { charity-id: charity-id }
      (merge charity { is-active: (not current-status) })
    )
    
    (ok (not current-status))
  )
)

;; Make a donation to a charity
(define-public (donate (charity-id uint) (amount uint) (message (optional (string-utf8 200))))
  (let
    (
      (charity (unwrap! (get-charity charity-id) ERR_CHARITY_NOT_FOUND))
      (charity-wallet (get wallet-address charity))
      (new-donation-id (+ (var-get total-donations) u1))
      (current-user-total (get-user-total-donations tx-sender charity-id))
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (get is-active charity) ERR_CHARITY_NOT_ACTIVE)
    
    ;; Transfer STX to charity wallet
    (try! (stx-transfer? amount tx-sender charity-wallet))
    
    ;; Record donation
    (map-set donations
      { donation-id: new-donation-id }
      {
        donor: tx-sender,
        charity-id: charity-id,
        amount: amount,
        donation-block: stacks-block-height,
        message: message
      }
    )
    
    ;; Update charity total received
    (map-set charities
      { charity-id: charity-id }
      (merge charity { total-received: (+ (get total-received charity) amount) })
    )
    
    ;; Update user donation total for this charity
    (map-set user-donations
      { user: tx-sender, charity-id: charity-id }
      (+ current-user-total amount)
    )
    
    ;; Update total donations count
    (var-set total-donations new-donation-id)
    
    (ok new-donation-id)
  )
)

;; Update charity information (only charity owner can update their own info)
(define-public (update-charity-info 
  (charity-id uint)
  (name (string-utf8 100))
  (description (string-utf8 500)))
  (let
    (
      (charity (unwrap! (get-charity charity-id) ERR_CHARITY_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get wallet-address charity)) ERR_UNAUTHORIZED)
    
    (map-set charities
      { charity-id: charity-id }
      (merge charity { name: name, description: description })
    )
    
    (ok true)
  )
)

;; Transfer contract ownership (only current owner)
(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (var-set contract-owner new-owner)
    (ok true)
  )
)

;; Emergency function to withdraw any stuck STX (only contract owner)
(define-public (emergency-withdraw (amount uint) (recipient principal))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (try! (stx-transfer? amount (as-contract tx-sender) recipient))
    (ok true)
  )
)