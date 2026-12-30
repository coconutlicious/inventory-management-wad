// Shows or hides the password on the login page
function togglePassword(boxId, show) {
    document.getElementById(boxId).type = show ? "text" : "password";
}
