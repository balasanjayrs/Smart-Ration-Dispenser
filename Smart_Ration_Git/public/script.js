// ============================================================
//  The frontend and API are deployed on the same domain.
// ============================================================
const API_BASE_URL = "";



// ============================================================
//  LOGOUT (all pages that have the button)
// ============================================================
const logoutButton = document.getElementById("logoutButton");
if (logoutButton) {
    logoutButton.addEventListener("click", function () {
        localStorage.clear();
        window.location.href = "index.html";
    });
}


// ============================================================
//  LOGIN PAGE (index.html)
// ============================================================
const loginForm = document.getElementById("loginForm");

if (loginForm) {
    loginForm.addEventListener("submit", async function (event) {
        event.preventDefault();

        const userId = document.getElementById("userId").value.trim();
        const password = document.getElementById("password").value.trim();
        const errorMessage = document.getElementById("errorMessage");
        errorMessage.textContent = "";

        try {
            const response = await fetch(`${API_BASE_URL}/api/login`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ username: userId, password: password })
            });
            const data = await response.json();

            if (response.ok && data.success) {
                localStorage.setItem("loggedInUser", JSON.stringify(data.user));
                window.location.href = "verify.html";
            } else {
                errorMessage.textContent = data.error || "Invalid User ID or Password!";
            }
        } catch (err) {
            console.error("Login fetch error:", err);
            errorMessage.textContent = `Could not reach the server: ${err.message}`;
        }
    });
}


// ============================================================
//  SMART CARD VERIFICATION (verify.html)
// ============================================================
const scanButton = document.getElementById("scanButton");
const scanArea = document.getElementById("scanArea");
const scanningMessage = document.getElementById("scanningMessage");
const cardDetails = document.getElementById("cardDetails");
const continueButton = document.getElementById("continueButton");
const cardNumberInput = document.getElementById("cardNumberInput");
const verifyError = document.getElementById("verifyError");
const familySection = document.getElementById("familySection");
const familyMemberList = document.getElementById("familyMemberList");

const memberIcons = {
    "Head": "👨", "Spouse": "👩", "Wife": "👩", "Husband": "👨",
    "Son": "👦", "Daughter": "👧", "Father": "👴", "Mother": "👵",
    "Brother": "👦", "Sister": "👧"
};

let hardwarePollTimer = null;

// ---- Real hardware auto-polling: checks /api/scan/latest every 1.5s while on this page ----
if (scanArea && document.getElementById("hardwareWaitingText")) {
    hardwarePollTimer = setInterval(pollForHardwareScan, 1500);
}

async function pollForHardwareScan() {
    // Don't poll once a card is already being shown
    if (cardDetails.style.display === "block") return;

    try {
        const response = await fetch(`${API_BASE_URL}/api/scan/latest`);
        const data = await response.json();

        if (data.found) {
            clearInterval(hardwarePollTimer);
            await fetch(`${API_BASE_URL}/api/scan/ack`, { method: "POST" }); // clear it so it doesn't repeat
            await handleScannedCard(data);
        }
    } catch (err) {
        // backend might just be momentarily unreachable - keep polling silently
    }
}

// Takes the /api/scan/latest payload (found:true shape) and shows it,
// also fetching the fuller card record (address/phone/age/relation) for display.
async function handleScannedCard(scanData) {
    try {
        const fullResponse = await fetch(`${API_BASE_URL}/api/verify/${encodeURIComponent(scanData.cardNumber)}`);
        const fullData = await fullResponse.json();
        showCardDetails(fullData, scanData.familyMembers); // merge: full details + fingerprintIds from hardware
    } catch (err) {
        // fall back to just what the scan gave us if the fuller lookup fails
        showCardDetails({
            cardId: scanData.cardId,
            name: scanData.holderName,
            cardNumber: scanData.cardNumber,
            cardType: scanData.cardType,
            familyMembers: scanData.familyMembers.length,
            members: scanData.familyMembers.map(m => ({ member_id: m.memberId, name: m.name, relation: "" })),
            address: "-"
        }, scanData.familyMembers);
    }
}

if (scanButton) {
    scanButton.addEventListener("click", async function () {
        const cardNumber = cardNumberInput.value.trim();
        verifyError.textContent = "";

        if (!cardNumber) {
            verifyError.textContent = "Please enter a card number.";
            return;
        }

        if (hardwarePollTimer) clearInterval(hardwarePollTimer);
        scanArea.style.display = "none";
        scanningMessage.style.display = "block";

        try {
            const response = await fetch(`${API_BASE_URL}/api/verify/${encodeURIComponent(cardNumber)}`);
            const data = await response.json();

            scanningMessage.style.display = "none";

            if (!response.ok || data.error) {
                scanArea.style.display = "block";
                verifyError.textContent = data.error || "Card not found.";
                return;
            }

            // Manual test path has no real fingerprintId data - pass null, falls back to simulation
            showCardDetails(data, null);
        } catch (err) {
            scanningMessage.style.display = "none";
            scanArea.style.display = "block";
            verifyError.textContent = "Could not reach the server. Is it running?";
        }
    });
}

// data = full card details (from /api/verify/:cardNumber shape: name, cardNumber, cardType, familyMembers (count), members[], address)
// hardwareFingerprints = array of {memberId, name, fingerprintId} from a real scan, or null if this was a manual test
function showCardDetails(data, hardwareFingerprints) {
    scanningMessage.style.display = "none";

    document.getElementById("cardName").textContent = data.name;
    document.getElementById("cardNumber").textContent = data.cardNumber;
    document.getElementById("cardType").textContent = data.cardType;
    document.getElementById("cardFamilyCount").textContent = data.familyMembers;
    document.getElementById("cardAddress").textContent = data.address || "-";

    localStorage.setItem("verifiedCard", JSON.stringify(data));

    // Pending dues, if any
    fetch(`${API_BASE_URL}/api/dues/${data.cardId}`)
        .then(r => r.json())
        .then(dues => {
            if (dues.length > 0) {
                const duesText = dues.map(d => `${d.pending_quantity}${d.unit || 'kg'} ${d.name}`).join(", ");
                document.getElementById("cardDues").textContent = duesText;
                document.getElementById("duesRow").style.display = "flex";
            }
        })
        .catch(() => {});

    // Build the family members list, attaching real fingerprintId + photo when we have it (from hardware scan)
    if (familyMemberList) {
        familyMemberList.innerHTML = "";
        data.members.forEach(function (member) {
            const icon = memberIcons[member.relation] || "🧑";
            let fingerprintId = null;
            let photoPath = member.photo_path || "";
            if (hardwareFingerprints) {
                const match = hardwareFingerprints.find(hf => hf.memberId === member.member_id);
                if (match) {
                    fingerprintId = match.fingerprintId;
                    if (match.photoPath) photoPath = match.photoPath;
                }
            }

            const memberDiv = document.createElement("div");
            memberDiv.className = "family-member";
            memberDiv.innerHTML = `
                <div class="member-info">
                    <div class="member-icon">${icon}</div>
                    <div>
                        <h3>${member.name}</h3>
                        <p>${member.relation || ""}${member.age ? ", age " + member.age : ""}</p>
                    </div>
                </div>
                <button type="button" class="select-member" data-member-id="${member.member_id}" data-member-name="${member.name}" data-fingerprint-id="${fingerprintId || ""}" data-photo-path="${photoPath}">
                    SELECT
                </button>
            `;
            familyMemberList.appendChild(memberDiv);
        });

        familyMemberList.querySelectorAll(".select-member").forEach(function (button) {
            button.addEventListener("click", function () {
                const memberId = button.getAttribute("data-member-id");
                const memberName = button.getAttribute("data-member-name");
                const fingerprintId = button.getAttribute("data-fingerprint-id");
                const photoPath = button.getAttribute("data-photo-path");

                localStorage.setItem("selectedMemberId", memberId);
                localStorage.setItem("selectedMemberName", memberName);
                localStorage.setItem("selectedMemberPhoto", photoPath || "");

                document.getElementById("selectedMemberName").textContent = memberName;

                familySection.style.display = "none";
                document.getElementById("fingerprintSection").style.display = "block";

                if (fingerprintId) {
                    startRealFingerprintCheck(memberId, fingerprintId);
                } else {
                    document.getElementById("fingerprintScanner").style.display = "block";
                }
            });
        });
    }

    cardDetails.style.display = "block";
}

if (continueButton) {
    continueButton.addEventListener("click", function () {
        cardDetails.style.display = "none";
        if (familySection) familySection.style.display = "block";
    });
}

// ---- Real fingerprint check (when hardware provided a fingerprintId) ----
async function startRealFingerprintCheck(memberId, fingerprintId) {
    document.getElementById("fingerprintScanner").style.display = "none";
    fingerprintScanning.style.display = "block";

    try {
        await fetch(`${API_BASE_URL}/api/select-member`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ memberId: parseInt(memberId), fingerprintId: parseInt(fingerprintId) })
        });
    } catch (err) {
        fingerprintScanning.style.display = "none";
        document.getElementById("fingerprintError").style.display = "block";
        return;
    }

    const fpPollTimer = setInterval(async function () {
        try {
            const response = await fetch(`${API_BASE_URL}/api/fp-status`);
            const data = await response.json();

            if (data.status === "ok") {
                clearInterval(fpPollTimer);
                fingerprintScanning.style.display = "none";
                fingerprintVerifying.style.display = "none";
                showMemberPhoto("verifiedMemberPhoto");
                const nameEl = document.getElementById("verifiedMemberName");
                if (nameEl) nameEl.textContent = localStorage.getItem("selectedMemberName") || "Identity successfully verified.";
                fingerprintSuccess.style.display = "block";
                setTimeout(function () { window.location.href = "commodities.html"; }, 1200);
            } else if (data.status === "fail") {
                clearInterval(fpPollTimer);
                fingerprintScanning.style.display = "none";
                fingerprintVerifying.style.display = "none";
                showMemberPhoto("failedMemberPhoto");
                document.getElementById("fingerprintError").style.display = "block";
            }
            // if still "pending", keep polling
        } catch (err) {
            // keep trying - backend might be momentarily unreachable
        }
    }, 1500);
}

function showMemberPhoto(imgElementId) {
    const photoPath = localStorage.getItem("selectedMemberPhoto");
    const imgEl = document.getElementById(imgElementId);
    if (imgEl && photoPath) {
        imgEl.src = photoPath;
        imgEl.style.display = "block";
        imgEl.onerror = function () { imgEl.style.display = "none"; }; // hide cleanly if the file isn't found
    }
}

// ---- Fingerprint simulation (fallback for manual testing without hardware) ----
const fingerprintButton = document.getElementById("fingerprintButton");
const fingerprintScanner = document.getElementById("fingerprintScanner");
const fingerprintScanning = document.getElementById("fingerprintScanning");
const fingerprintVerifying = document.getElementById("fingerprintVerifying");
const fingerprintSuccess = document.getElementById("fingerprintSuccess");
const retryFingerprint = document.getElementById("retryFingerprint");

if (fingerprintButton) {
    fingerprintButton.addEventListener("click", function () {
        fingerprintScanner.style.display = "none";
        fingerprintScanning.style.display = "block";

        setTimeout(function () {
            fingerprintScanning.style.display = "none";
            fingerprintVerifying.style.display = "block";

            setTimeout(function () {
                fingerprintVerifying.style.display = "none";
                showMemberPhoto("verifiedMemberPhoto");
                const nameEl = document.getElementById("verifiedMemberName");
                if (nameEl) nameEl.textContent = localStorage.getItem("selectedMemberName") || "Identity successfully verified.";
                fingerprintSuccess.style.display = "block";

                setTimeout(function () {
                    window.location.href = "commodities.html";
                }, 1200);
            }, 1500);
        }, 1500);
    });
}

if (retryFingerprint) {
    retryFingerprint.addEventListener("click", function () {
        document.getElementById("fingerprintError").style.display = "none";
        fingerprintScanner.style.display = "block";
    });
}


// ============================================================
//  COMMODITIES PAGE (commodities.html)
// ============================================================
const commodityList = document.getElementById("commodityList");

let liveProducts = [];
let quotaMap = {};              // { product_id: monthly_quota }
let priceMap = {};              // { product_id: effective price - overrides the flat product price when set }
const liveQuantities = {};

if (commodityList) {
    const verifiedCard = JSON.parse(localStorage.getItem("verifiedCard") || "null");
    if (verifiedCard) {
        document.getElementById("userName").textContent = verifiedCard.name;
        document.getElementById("userCardNumber").textContent = verifiedCard.cardNumber;
    }

    loadProductsAndQuota(verifiedCard ? verifiedCard.cardType : null);
}

async function loadProductsAndQuota(cardType) {
    try {
        const productsResponse = await fetch(`${API_BASE_URL}/api/products`);
        liveProducts = await productsResponse.json();

        quotaMap = {};
        priceMap = {};
        if (cardType) {
            try {
                const quotaResponse = await fetch(`${API_BASE_URL}/api/quota/${cardType}`);
                const quotaRows = await quotaResponse.json();
                quotaRows.forEach(function (row) {
                    quotaMap[row.product_id] = parseFloat(row.monthly_quota);
                    priceMap[row.product_id] = parseFloat(row.effective_price);
                });
            } catch (e) { /* quota is optional */ }
        }

        commodityList.innerHTML = "";

        liveProducts.forEach(function (product) {
            liveQuantities[product.product_id] = 0;
            const limit = quotaMap[product.product_id];
            const price = priceMap[product.product_id] !== undefined
                ? priceMap[product.product_id]
                : parseFloat(product.price_per_unit);

            const item = document.createElement("div");
            item.className = "commodity-item";
            item.innerHTML = `
                <div class="commodity-info">
                    <h3>${product.name}</h3>
                    <p>₹${price.toFixed(2)} / ${product.unit}</p>
                    ${limit !== undefined ? `<p style="color:#666; font-size:12px; font-weight:normal;">Limit: ${limit}${product.unit}</p>` : ""}
                </div>
                <div class="quantity-control">
                    <button type="button" class="minus" data-id="${product.product_id}">−</button>
                    <span id="qty-${product.product_id}">0</span>
                    <button type="button" class="plus" data-id="${product.product_id}">+</button>
                </div>
            `;
            commodityList.appendChild(item);
        });

        commodityList.querySelectorAll(".plus").forEach(function (button) {
            button.addEventListener("click", function () {
                const id = button.getAttribute("data-id");
                const limit = quotaMap[id];
                const error = document.getElementById("commodityError");
                const step = 0.5;

                if (limit !== undefined && liveQuantities[id] + step > limit) {
                    error.textContent = `Quota limit reached for this item (max ${limit}).`;
                    return;
                }
                error.textContent = "";
                liveQuantities[id] = parseFloat((liveQuantities[id] + step).toFixed(2));
                updateCommodityPage();
            });
        });
        commodityList.querySelectorAll(".minus").forEach(function (button) {
            button.addEventListener("click", function () {
                const id = button.getAttribute("data-id");
                const step = 0.5;
                if (liveQuantities[id] > 0) {
                    liveQuantities[id] = parseFloat((liveQuantities[id] - step).toFixed(2));
                    if (liveQuantities[id] < 0) liveQuantities[id] = 0;
                }
                updateCommodityPage();
            });
        });
    } catch (err) {
        commodityList.innerHTML = `<p style="color:#c9001b; text-align:center;">Could not load commodities. Is the server running?</p>`;
    }
}

function updateCommodityPage() {
    let total = 0;
    liveProducts.forEach(function (product) {
        const qty = liveQuantities[product.product_id] || 0;
        const qtyElement = document.getElementById("qty-" + product.product_id);
        if (qtyElement) qtyElement.textContent = qty;
        const price = priceMap[product.product_id] !== undefined
            ? priceMap[product.product_id]
            : parseFloat(product.price_per_unit);
        total += qty * price;
    });
    const totalElement = document.getElementById("totalAmount");
    if (totalElement) totalElement.textContent = "₹" + total.toFixed(2);
}

const paymentButton = document.getElementById("paymentButton");

if (paymentButton) {
    paymentButton.addEventListener("click", function () {
        const error = document.getElementById("commodityError");
        error.textContent = "";

        const selectedItems = [];
        let total = 0;

        liveProducts.forEach(function (product) {
            const qty = liveQuantities[product.product_id] || 0;
            if (qty > 0) {
                const price = priceMap[product.product_id] !== undefined
                    ? priceMap[product.product_id]
                    : parseFloat(product.price_per_unit);
                selectedItems.push({
                    productId: product.product_id,
                    name: product.name,
                    unit: product.unit,
                    quantityOrdered: qty,
                    pricePerUnit: price
                });
                total += qty * price;
            }
        });

        if (selectedItems.length === 0) {
            error.textContent = "Please select at least one commodity.";
            return;
        }

        localStorage.setItem("selectedItems", JSON.stringify(selectedItems));
        localStorage.setItem("totalAmount", total);

        window.location.href = "payment.html";
    });
}


// ============================================================
//  PAYMENT PAGE (payment.html)
// ============================================================
const billItems = document.getElementById("billItems");
const paymentTotal = document.getElementById("paymentTotal");
const confirmPaymentButton = document.getElementById("confirmPaymentButton");
const paymentSuccess = document.getElementById("paymentSuccess");
const paymentMessage = document.getElementById("paymentMessage");
const finishButton = document.getElementById("finishButton");

const showUpiButton = document.getElementById("showUpiButton");
const showCashButton = document.getElementById("showCashButton");
const upiSection = document.getElementById("upiSection");
const cashSection = document.getElementById("cashSection");
const cashReceivedInput = document.getElementById("cashReceivedInput");
const changeDueText = document.getElementById("changeDueText");

let pageSelectedItems = [];
let pageTotalAmount = 0;
let selectedPaymentMethod = "upi";

if (billItems && paymentTotal) {
    pageSelectedItems = JSON.parse(localStorage.getItem("selectedItems") || "[]");
    pageTotalAmount = Number(localStorage.getItem("totalAmount")) || 0;

    pageSelectedItems.forEach(function (item) {
        const itemTotal = item.quantityOrdered * item.pricePerUnit;
        const billItem = document.createElement("div");
        billItem.className = "bill-item";
        billItem.innerHTML = `
            <span>${item.name} × ${item.quantityOrdered}${item.unit}</span>
            <strong>₹${itemTotal.toFixed(2)}</strong>
        `;
        billItems.appendChild(billItem);
    });

    paymentTotal.textContent = "₹" + pageTotalAmount.toFixed(2);
}

if (showUpiButton && showCashButton) {
    showUpiButton.addEventListener("click", function () {
        selectedPaymentMethod = "upi";
        upiSection.style.display = "block";
        cashSection.style.display = "none";
        showUpiButton.style.background = "#c9001b";
        showCashButton.style.background = "#888";
    });

    showCashButton.addEventListener("click", function () {
        selectedPaymentMethod = "cash";
        upiSection.style.display = "none";
        cashSection.style.display = "block";
        showCashButton.style.background = "#c9001b";
        showUpiButton.style.background = "#888";
    });
}

if (cashReceivedInput) {
    cashReceivedInput.addEventListener("input", function () {
        const received = parseFloat(cashReceivedInput.value) || 0;
        const change = received - pageTotalAmount;
        if (received > 0) {
            changeDueText.textContent = change >= 0
                ? `Change to give: ₹${change.toFixed(2)}`
                : `Still short: ₹${Math.abs(change).toFixed(2)}`;
        } else {
            changeDueText.textContent = "";
        }
    });
}

if (confirmPaymentButton) {
    confirmPaymentButton.addEventListener("click", async function () {
        const verifiedCard = JSON.parse(localStorage.getItem("verifiedCard") || "null");
        const loggedInUser = JSON.parse(localStorage.getItem("loggedInUser") || "null");
        const selectedMemberId = localStorage.getItem("selectedMemberId");

        if (!verifiedCard || !loggedInUser) {
            paymentMessage.textContent = "Missing card or login info. Please start over.";
            return;
        }

        let amountReceived = null;
        if (selectedPaymentMethod === "cash") {
            amountReceived = parseFloat(cashReceivedInput.value) || 0;
            if (amountReceived < pageTotalAmount) {
                paymentMessage.textContent = "Cash received must be at least the total amount.";
                return;
            }
        }

        confirmPaymentButton.style.display = "none";
        paymentMessage.style.display = "block";
        paymentMessage.textContent = "Processing payment...";

        try {
            const response = await fetch(`${API_BASE_URL}/api/transaction`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    cardId: verifiedCard.cardId,
                    memberId: selectedMemberId || verifiedCard.members[0].member_id,
                    workerId: loggedInUser.user_id,
                    paymentMethod: selectedPaymentMethod,
                    amountReceived: amountReceived,
                    items: pageSelectedItems.map(function (item) {
                        return { productId: item.productId, quantityOrdered: item.quantityOrdered };
                    })
                })
            });
            const result = await response.json();

            if (response.ok && result.success) {
                paymentMessage.style.display = "none";

                if (result.partialDispense) {
                    const successText = paymentSuccess.querySelector("p");
                    if (successText) {
                        successText.textContent = "Some items were only partially available. The remaining amount has been recorded and will be added to your next visit.";
                    }
                }

                // Now trigger REAL hardware dispensing for whatever actually got approved
                await dispenseOnHardware(result.items);
            } else {
                paymentMessage.textContent = result.error || "Payment failed. Please try again.";
                confirmPaymentButton.style.display = "block";
            }
        } catch (err) {
            paymentMessage.textContent = "Could not reach the server. Is it running?";
            confirmPaymentButton.style.display = "block";
        }
    });
}

// Gate mapping matches the hardware's 4 physical product chambers: 0=Rice, 1=Wheat, 2=Sugar, 3=Dal
// Oil is intentionally NOT in this map - the hardware only has 4 chambers (gate 4 is the
// shared weighing-release gate, not a 5th product). Oil is still sold and charged for on the
// website, it's just never sent to the hardware to be physically dispensed.
const GATE_BY_PRODUCT_NAME = { "Rice": 0, "Wheat": 1, "Sugar": 2, "Dal": 3 };

async function dispenseOnHardware(transactionItems) {
    const dispensingSection = document.getElementById("dispensingSection");
    const dispensingProgressText = document.getElementById("dispensingProgressText");

    try {
        // Need product names to map to gate numbers
        const productsResponse = await fetch(`${API_BASE_URL}/api/products`);
        const products = await productsResponse.json();
        const idToName = {};
        products.forEach(p => { idToName[p.product_id] = p.name; });

        const orderItems = [];
        const manualCollectItems = [];

        transactionItems
            .filter(item => item.actualWeight > 0)
            .forEach(item => {
                const name = idToName[item.productId];
                const gate = GATE_BY_PRODUCT_NAME[name];
                if (gate !== undefined) {
                    orderItems.push({ gate, grams: Math.round(item.actualWeight * 1000) });
                } else {
                    manualCollectItems.push(name); // e.g. Oil - sold, but not hardware-dispensed
                }
            });

        if (manualCollectItems.length > 0) {
            const note = document.createElement("p");
            note.style.color = "#b40016";
            note.style.fontWeight = "bold";
            note.textContent = `Please collect separately (not machine-dispensed): ${manualCollectItems.join(", ")}`;
            paymentSuccess.insertBefore(note, paymentSuccess.querySelector(".finish-button"));
        }

        if (orderItems.length === 0) {
            paymentSuccess.style.display = "block";
            return;
        }

        dispensingSection.style.display = "block";
        dispensingProgressText.textContent = "Sending order to dispenser...";

        const orderResponse = await fetch(`${API_BASE_URL}/api/order`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ items: orderItems })
        });
        const orderResult = await orderResponse.json();

        if (orderResult.status !== "ok") {
            dispensingProgressText.textContent = "Could not start dispensing. Showing payment as complete anyway.";
            setTimeout(function () {
                dispensingSection.style.display = "none";
                paymentSuccess.style.display = "block";
            }, 2000);
            return;
        }

        // Poll for dispensing progress
        const orderPollTimer = setInterval(async function () {
            try {
                const statusResponse = await fetch(`${API_BASE_URL}/api/order-status`);
                const status = await statusResponse.json();

                if (status.allDone) {
                    clearInterval(orderPollTimer);
                    dispensingProgressText.textContent = "All items dispensed!";
                    setTimeout(function () {
                        dispensingSection.style.display = "none";
                        paymentSuccess.style.display = "block";
                    }, 1000);
                } else {
                    dispensingProgressText.textContent =
                        `Dispensing gate ${status.currentGate} (${status.completedGates.length}/${orderItems.length} done)...`;
                }
            } catch (err) {
                // keep trying
            }
        }, 1500);
    } catch (err) {
        // If anything about the hardware step fails, still show payment success -
        // the money/database side already succeeded, dispensing is a separate concern
        dispensingSection.style.display = "none";
        paymentSuccess.style.display = "block";
    }
}

if (finishButton) {
    finishButton.addEventListener("click", function () {
        // Keep the worker logged in - only clear this customer's transaction data
        localStorage.removeItem("selectedItems");
        localStorage.removeItem("totalAmount");
        localStorage.removeItem("verifiedCard");
        localStorage.removeItem("selectedMemberId");
        localStorage.removeItem("selectedMemberName");
        window.location.href = "verify.html";
    });
}
