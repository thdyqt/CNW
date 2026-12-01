(function () {
    function setToggleState(toggle, isVisible) {
        toggle.innerHTML = isVisible
            ? '<i class="fa-regular fa-eye-slash" aria-hidden="true"></i>'
            : '<i class="fa-regular fa-eye" aria-hidden="true"></i>';
        const label = isVisible ? "Ẩn mật khẩu" : "Hiện mật khẩu";
        toggle.setAttribute("aria-pressed", String(isVisible));
        toggle.setAttribute("aria-label", label);
        toggle.setAttribute("title", label);
    }

    document.addEventListener("DOMContentLoaded", function () {
        document.querySelectorAll("[data-password-toggle]").forEach(function (toggle) {
            const input = document.getElementById(toggle.getAttribute("aria-controls"));
            const isVisible = input ? input.type === "text" : false;
            setToggleState(toggle, isVisible);
        });
    });

    document.addEventListener("click", function (event) {
        const toggle = event.target.closest("[data-password-toggle]");
        if (!toggle) return;

        const input = document.getElementById(toggle.getAttribute("aria-controls"));
        if (!input) return;

        const showPassword = input.type === "password";
        input.type = showPassword ? "text" : "password";
        setToggleState(toggle, showPassword);
    });
})();
