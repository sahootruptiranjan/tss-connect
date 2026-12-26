/**
 * TSS Connect - Client-side UX helpers
 * Accessible validation syncing, password toggles, submit spinners,
 * toast management, and modal helpers.
 */
(function () {
  'use strict';

  // 1. Password visibility toggles (accessible aria-pressed pattern)
  document.addEventListener('click', function (event) {
    const toggleBtn = event.target.closest('[data-toggle-password]');
    if (!toggleBtn) return;
    const targetId = toggleBtn.getAttribute('data-toggle-password');
    const input = document.getElementById(targetId);
    if (!input) return;
    const isHidden = input.type === 'password';
    input.type = isHidden ? 'text' : 'password';
    toggleBtn.setAttribute('aria-pressed', isHidden ? 'true' : 'false');
    toggleBtn.setAttribute('aria-label', isHidden ? 'Hide password' : 'Show password');
    const icon = toggleBtn.querySelector('i');
    if (icon) {
      icon.classList.toggle('fa-eye', !isHidden);
      icon.classList.toggle('fa-eye-slash', isHidden);
    }
  });

  // 2. Confirm password matching constraint
  const confirmPwd = document.getElementById('confirmPassword');
  const pwd = document.getElementById('password');
  if (confirmPwd && pwd) {
    const validateMatch = () => {
      if (confirmPwd.value && confirmPwd.value !== pwd.value) {
        confirmPwd.setCustomValidity('Passwords do not match.');
      } else {
        confirmPwd.setCustomValidity('');
      }
    };
    confirmPwd.addEventListener('input', validateMatch);
    pwd.addEventListener('input', validateMatch);
  }

  // 3. Polite ARIA live region for validation feedback + :user-invalid fallback
  const announcer = document.createElement('div');
  announcer.setAttribute('aria-live', 'polite');
  announcer.className = 'visually-hidden';
  document.body.appendChild(announcer);

  const supportsUserInvalid = window.CSS && CSS.supports && CSS.supports('selector(:user-invalid)');
  const interacted = new WeakSet();

  function syncFieldValidity(el, announce) {
    if (!el || !el.matches || !el.matches('input, select, textarea')) return;
    const invalid = !el.checkValidity();
    if (!supportsUserInvalid && interacted.has(el)) {
      el.classList.toggle('is-user-invalid', invalid);
    }
    el.setAttribute('aria-invalid', interacted.has(el) && invalid ? 'true' : 'false');
    if (announce && invalid && el.dataset.errorMsg) {
      announcer.textContent = '';
      setTimeout(function () {
        announcer.textContent = el.dataset.errorMsg;
      }, 250);
    }
  }

  document.addEventListener('blur', function (e) {
    if (!e.target || !e.target.matches || !e.target.matches('input, select, textarea')) return;
    if (e.target.value !== '') {
      interacted.add(e.target);
      syncFieldValidity(e.target, true);
    }
  }, true);

  document.addEventListener('input', function (e) {
    if (interacted.has(e.target)) {
      syncFieldValidity(e.target, false);
    }
  });

  document.addEventListener('invalid', function (e) {
    interacted.add(e.target);
    syncFieldValidity(e.target, false);
  }, true);

  // 4. Prevent double form submission & show lightweight loading indicator
  document.addEventListener('submit', function (e) {
    const form = e.target;
    if (!form.matches('form')) return;
    if (!form.checkValidity()) {
      const firstInvalid = form.querySelector(':invalid');
      if (firstInvalid) firstInvalid.focus();
      return;
    }
    if (form.dataset.noSpinner === 'true') return;
    const submitBtn = form.querySelector('button[type="submit"]:not([data-keep-label])');
    if (submitBtn && !submitBtn.disabled) {
      const loadingText = submitBtn.getAttribute('data-loading-text');
      submitBtn.disabled = true;
      if (loadingText) {
        submitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2" aria-hidden="true"></span>' + loadingText;
      }
    }
  });

  // 5. Confirmation dialogs for destructive actions
  document.addEventListener('submit', function (e) {
    const msg = e.target.getAttribute('data-confirm');
    if (msg && !window.confirm(msg)) {
      e.preventDefault();
    }
  });

  // 6. Demo wallet quick-amount pills
  document.addEventListener('click', function (e) {
    const chip = e.target.closest('[data-quick-amount]');
    if (!chip) return;
    const targetInput = document.getElementById(chip.getAttribute('data-target') || 'topupAmount');
    if (targetInput) {
      targetInput.value = chip.getAttribute('data-quick-amount');
      targetInput.focus();
    }
  });

  // 7. Auto-hide persistent toasts gracefully (unless focused)
  document.querySelectorAll('.tss-toast').forEach(function (toast) {
    if (typeof toast.showPopover === 'function') {
      try { toast.showPopover(); } catch (err) { toast.classList.add('toast-visible'); }
    } else {
      toast.classList.add('toast-visible');
    }
    const dismissBtn = toast.querySelector('[data-dismiss-toast]');
    const hideToast = function () {
      if (typeof toast.hidePopover === 'function') {
        try { toast.hidePopover(); } catch (err) {}
      }
      toast.classList.remove('toast-visible');
      toast.remove();
    };
    if (dismissBtn) {
      dismissBtn.addEventListener('click', hideToast);
    }
    let timer = setTimeout(hideToast, 6500);
    toast.addEventListener('focusin', function () { clearTimeout(timer); });
    toast.addEventListener('mouseenter', function () { clearTimeout(timer); });
    toast.addEventListener('mouseleave', function () {
      timer = setTimeout(hideToast, 3500);
    });
  });

  // 8. Admin Edit Student Modal prefill
  const editStudentModal = document.getElementById('editStudentModal');
  if (editStudentModal) {
    editStudentModal.addEventListener('show.bs.modal', function (event) {
      const btn = event.relatedTarget;
      if (!btn) return;
      document.getElementById('editStudentId').value = btn.getAttribute('data-id') || '';
      document.getElementById('editStudentName').value = btn.getAttribute('data-name') || '';
      document.getElementById('editStudentPhone').value = btn.getAttribute('data-phone') || '';
      document.getElementById('editStudentCollege').value = btn.getAttribute('data-college') || '';
      document.getElementById('editStudentDept').value = btn.getAttribute('data-dept') || '';
      document.getElementById('editStudentCourse').value = btn.getAttribute('data-course') || '';
      document.getElementById('editStudentYear').value = btn.getAttribute('data-year') || '';
      document.getElementById('editStudentActive').checked = btn.getAttribute('data-active') === 'true';
    });
  }

  // 9. Admin Edit Category Modal prefill
  const editCatModal = document.getElementById('categoryModal');
  if (editCatModal) {
    editCatModal.addEventListener('show.bs.modal', function (event) {
      const btn = event.relatedTarget;
      if (!btn) return;
      document.getElementById('catId').value = btn.getAttribute('data-id') || '0';
      document.getElementById('catName').value = btn.getAttribute('data-name') || '';
      document.getElementById('catDesc').value = btn.getAttribute('data-desc') || '';
      document.getElementById('catIcon').value = btn.getAttribute('data-icon') || 'fa-solid fa-briefcase';
      document.getElementById('catColor').value = btn.getAttribute('data-color') || '#4F46E5';
      document.getElementById('catActive').checked = btn.getAttribute('data-active') !== 'false';
      document.getElementById('categoryModalLabel').textContent =
        btn.getAttribute('data-id') && btn.getAttribute('data-id') !== '0'
          ? 'Edit Service Category' : 'Add Service Category';
    });
  }

  // 10. Auto-scroll chat container to newest message
  const chatBox = document.getElementById('chatMessagesBox');
  if (chatBox) {
    chatBox.scrollTop = chatBox.scrollHeight;
  }
})();
