(function () {
    function updateButton(btn, isVisible) {
        btn.innerHTML = isVisible
            ? '<i class="fa-regular fa-eye-slash" aria-hidden="true"></i>'
            : '<i class="fa-regular fa-eye" aria-hidden="true"></i>';
        const label = isVisible ? "Ẩn mật khẩu" : "Hiện mật khẩu";
        btn.setAttribute("aria-pressed", String(isVisible));
        btn.setAttribute("aria-label", label);
        btn.setAttribute("title", label);
    }

    function enhancePasswordInputs() {
        document.querySelectorAll('input[type="password"]').forEach(function (input) {
            if (input.closest(".password-input-wrap")) return;

            const wrap = document.createElement("div");
            wrap.className = "password-input-wrap";
            input.parentNode.insertBefore(wrap, input);
            wrap.appendChild(input);

            const btn = document.createElement("button");
            btn.type = "button";
            btn.className = "password-toggle-btn";
            updateButton(btn, false);
            wrap.appendChild(btn);

            if (input.offsetHeight > 0) {
                btn.style.top = Math.round(input.offsetHeight / 2) + "px";
            }

            btn.addEventListener("click", function () {
                const showPassword = input.type === "password";
                input.type = showPassword ? "text" : "password";
                updateButton(btn, showPassword);
            });
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", enhancePasswordInputs);
    } else {
        enhancePasswordInputs();
    }
})();
