<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Sign in"/>
<c:set var="bodyClass" value="auth-page"/>
<%@ include file="header.jsp" %>
<section class="auth-wrap">
    <p class="eyebrow">WELCOME BACK</p>
    <h1>Sign in to your account</h1>
    <c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
    <c:if test="${not empty errorMessage}"><div class="alert" role="alert"><c:out value="${errorMessage}"/></div></c:if>
    <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
        <input type="hidden" name="action" value="login">
        <label>Email address<input type="email" name="email" autocomplete="email" maxlength="190" required></label>
        <label>Password<input type="password" name="password" autocomplete="current-password" maxlength="72" required></label>
        <button class="button button-dark button-full" type="submit">Sign in</button>
    </form>
    <p class="form-note">New to Karan Shop? <a href="${pageContext.request.contextPath}/shop?action=register">Create an account</a></p>
    <p class="form-note">Store administrator? <a href="${pageContext.request.contextPath}/shop?action=admin-login">Use admin sign in</a></p>
</section>
<%@ include file="footer.jsp" %>
