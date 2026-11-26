<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Admin sign in"/>
<c:set var="bodyClass" value="auth-page"/>
<%@ include file="header.jsp" %>
<section class="auth-wrap auth-admin-wrap">
    <p class="eyebrow">KARAN SHOP MANAGEMENT</p>
    <h1>Welcome back, admin.</h1>
    <p class="muted">Use your administrator account to access store management.</p>
    <c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
    <c:if test="${not empty errorMessage}"><div class="alert" role="alert"><c:out value="${errorMessage}"/></div></c:if>
    <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
        <input type="hidden" name="action" value="admin-login">
        <label>Admin email<input type="email" name="email" autocomplete="username" maxlength="190" placeholder="name@company.com" required></label>
        <label>Password<input type="password" name="password" autocomplete="current-password" maxlength="72" required></label>
        <button class="button button-dark button-full" type="submit">Sign in to admin</button>
    </form>
    <p class="form-note"><a href="${pageContext.request.contextPath}/shop?action=login">← Customer sign in</a></p>
</section>
<%@ include file="footer.jsp" %>
