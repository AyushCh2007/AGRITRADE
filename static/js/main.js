/**
 * AgriTrade — Vanilla JavaScript UI Helpers
 * Plain JS only — No jQuery, no frameworks, no CDN dependencies.
 */

document.addEventListener('DOMContentLoaded', () => {
    // ----------------------------------------------------------------------
    // 1. Mobile Navigation Toggle
    // ----------------------------------------------------------------------
    const navToggleBtn = document.querySelector('.nav-toggle-btn');
    const navbarNav = document.querySelector('.navbar-nav');

    if (navToggleBtn && navbarNav) {
        navToggleBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            const isOpen = navbarNav.classList.toggle('is-open');
            navToggleBtn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
        });

        // Close mobile nav when clicking outside
        document.addEventListener('click', (e) => {
            if (navbarNav.classList.contains('is-open') && !navbarNav.contains(e.target) && !navToggleBtn.contains(e.target)) {
                navbarNav.classList.remove('is-open');
                navToggleBtn.setAttribute('aria-expanded', 'false');
            }
        });
    }

    // ----------------------------------------------------------------------
    // 2. Flash Messages (Auto-dismiss + Manual Dismiss Button)
    // ----------------------------------------------------------------------
    const flashMessages = document.querySelectorAll('.flash-message');

    flashMessages.forEach((msg) => {
        // Close button click handler
        const closeBtn = msg.querySelector('.flash-close-btn');
        if (closeBtn) {
            closeBtn.addEventListener('click', () => {
                dismissFlash(msg);
            });
        }

        // Auto-dismiss after 5 seconds with graceful fade
        setTimeout(() => {
            dismissFlash(msg);
        }, 5000);
    });

    function dismissFlash(el) {
        if (!el || el.classList.contains('fade-out')) return;
        el.classList.add('fade-out');
        setTimeout(() => {
            el.style.display = 'none';
        }, 250);
    }

    // ----------------------------------------------------------------------
    // 3. Confirmation Dialogs ([data-confirm])
    // ----------------------------------------------------------------------
    const confirmElements = document.querySelectorAll('[data-confirm]');

    confirmElements.forEach((el) => {
        el.addEventListener('click', (e) => {
            const message = el.getAttribute('data-confirm') || 'Are you sure you want to proceed?';
            const confirmed = window.confirm(message);

            if (!confirmed) {
                e.preventDefault();
                e.stopPropagation();
                return false;
            }

            // If confirmed and element is a submit button, submit its parent form
            if (el.type === 'submit' || (el.tagName === 'BUTTON' && el.getAttribute('type') === 'submit')) {
                const form = el.closest('form');
                if (form) {
                    // Let the native form submit proceed
                    return true;
                }
            }

            // For links or other elements, allow default navigation to proceed
            return true;
        });
    });

    // ----------------------------------------------------------------------
    // 4. Client-side Image Upload Preview
    // ----------------------------------------------------------------------
    const imageInputs = document.querySelectorAll('input[type="file"][accept*="image"]');

    imageInputs.forEach((input) => {
        input.addEventListener('change', () => {
            const file = input.files && input.files[0];
            const previewTargetId = input.getAttribute('data-preview-target') || 'image-preview';
            const previewEl = document.getElementById(previewTargetId);

            if (file && previewEl) {
                // Ensure file is an image
                if (!file.type.startsWith('image/')) return;

                const objectUrl = URL.createObjectURL(file);
                if (previewEl.tagName === 'IMG') {
                    previewEl.src = objectUrl;
                    previewEl.style.display = 'block';
                } else {
                    previewEl.style.backgroundImage = `url("${objectUrl}")`;
                    previewEl.style.backgroundSize = 'cover';
                    previewEl.style.backgroundPosition = 'center';
                }
            }
        });
    });

    // ----------------------------------------------------------------------
    // 5. Live Order Total Calculator (Display Only)
    // ----------------------------------------------------------------------
    const calcQtyInput = document.querySelector('[data-calc-qty]');
    const calcPriceEl = document.querySelector('[data-calc-price]');
    const calcTotalDisplay = document.querySelector('[data-calc-total]');

    if (calcQtyInput && calcPriceEl && calcTotalDisplay) {
        const updateEstimate = () => {
            const unitPrice = parseFloat(calcPriceEl.getAttribute('data-calc-price') || calcPriceEl.textContent.replace(/[^0-9.]/g, '')) || 0;
            const qty = parseFloat(calcQtyInput.value) || 0;
            const total = qty * unitPrice;

            calcTotalDisplay.textContent = new Intl.NumberFormat('en-IN', {
                style: 'currency',
                currency: 'INR',
                maximumFractionDigits: 2
            }).format(total);
        };

        calcQtyInput.addEventListener('input', updateEstimate);
        calcQtyInput.addEventListener('change', updateEstimate);
        // Initial run
        updateEstimate();
    }

    // ----------------------------------------------------------------------
    // 6. Selectable Card Radio Options
    // ----------------------------------------------------------------------
    const cardSelectors = document.querySelectorAll('.card-selector-option');

    cardSelectors.forEach((card) => {
        const radio = card.querySelector('input[type="radio"]');
        if (radio) {
            if (radio.checked) {
                card.classList.add('is-selected');
            }

            card.addEventListener('click', (e) => {
                if (e.target !== radio) {
                    radio.checked = true;
                }
                // Deselect siblings in the same group
                const groupName = radio.name;
                document.querySelectorAll(`input[type="radio"][name="${groupName}"]`).forEach((r) => {
                    const parentCard = r.closest('.card-selector-option');
                    if (parentCard) {
                        parentCard.classList.toggle('is-selected', r.checked);
                    }
                });
            });

            radio.addEventListener('change', () => {
                const groupName = radio.name;
                document.querySelectorAll(`input[type="radio"][name="${groupName}"]`).forEach((r) => {
                    const parentCard = r.closest('.card-selector-option');
                    if (parentCard) {
                        parentCard.classList.toggle('is-selected', r.checked);
                    }
                });
            });
        }
    });
});
