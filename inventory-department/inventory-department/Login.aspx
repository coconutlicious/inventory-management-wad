<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="inventory_department.Login" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Administrator login | STOk Mart</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/bootstrap/5.3.3/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Barlow:wght@400;500;600&amp;family=Barlow+Condensed:wght@600;700&amp;display=swap" rel="stylesheet" />
    <link href="~/Content/stok.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="row g-0 login">
            <div class="col-lg-6 login-art">
                <span class="brand">STO<span>k</span> Mart</span>
                <svg viewBox="0 0 560 360" class="d-none d-lg-block" aria-hidden="true">
                    <g fill="#F5B82E">
                        <rect x="36" y="42" width="92" height="70" />
                        <rect x="330" y="162" width="110" height="70" />
                        <rect x="150" y="296" width="80" height="56" />
                    </g>
                    <g fill="#DCE8E5">
                        <rect x="140" y="62" width="70" height="50" />
                        <rect x="390" y="30" width="120" height="82" />
                        <rect x="36" y="172" width="70" height="60" />
                        <rect x="118" y="150" width="104" height="82" />
                        <rect x="300" y="282" width="96" height="70" />
                        <rect x="408" y="300" width="96" height="52" />
                    </g>
                    <g fill="#4E8F83">
                        <rect x="222" y="32" width="60" height="80" />
                        <rect x="452" y="182" width="58" height="50" />
                        <rect x="36" y="272" width="102" height="80" />
                    </g>
                    <g fill="#8FB5AD">
                        <rect x="8" y="112" width="544" height="8" />
                        <rect x="8" y="232" width="544" height="8" />
                        <rect x="8" y="352" width="544" height="8" />
                        <rect x="8" y="8" width="8" height="352" />
                        <rect x="544" y="8" width="8" height="352" />
                    </g>
                </svg>
                <p class="mb-0">Inventory Department, Seri Harmoni Convention and Leisure Centre</p>
            </div>
            <div class="col-lg-6 d-flex align-items-center justify-content-center p-4">
                <asp:Panel ID="pnlLogin" runat="server" CssClass="login-box" DefaultButton="btnLogin">
                    <h1>Administrator login</h1>
                    <p class="text-secondary">Use your administrator account.</p>
                    <asp:Label ID="lblError" runat="server" EnableViewState="false" Visible="false" CssClass="alert alert-danger d-block" role="alert" />

                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label">Username</asp:Label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" MaxLength="50" />
                        <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername" ErrorMessage="Enter your username." CssClass="error" Display="Dynamic" />
                    </div>
                    <div class="mb-2">
                        <asp:Label runat="server" AssociatedControlID="txtPassword" CssClass="form-label">Password</asp:Label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" MaxLength="100" />
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword" ErrorMessage="Enter your password." CssClass="error" Display="Dynamic" />
                    </div>
                    <label class="mb-3">
                        <input type="checkbox" class="form-check-input me-2" onclick="togglePassword('<%= txtPassword.ClientID %>', this.checked)" />Show password</label>

                    <asp:Button ID="btnLogin" runat="server" Text="Log in" CssClass="btn btn-stok w-100" OnClick="btnLogin_Click" />
                    <p class="small text-secondary mt-3">You will be logged out after 20 minutes without activity.</p>
                </asp:Panel>
            </div>
        </div>
    </form>
    <script src="Scripts/stok.js"></script>
</body>
</html>
