<%@ page pageEncoding="UTF-8" %>
</main>
<footer class="site-footer">
    <div class="footer-main">
        <div>
            <a class="brand footer-brand" href="${pageContext.request.contextPath}/shop">
                <span class="brand-mark">K</span><span>Karan<span class="brand-light"> Shop</span></span>
            </a>
            <p>Everyday finds, thoughtfully picked.</p>
        </div>
        <div>
            <h2>Explore</h2>
            <a href="${pageContext.request.contextPath}/shop?action=products">All products</a>
            <a href="${pageContext.request.contextPath}/shop?action=orders">Order history</a>
            <a href="${pageContext.request.contextPath}/shop?action=profile">My account</a>
        </div>
        <div>
            <h2>Need help?</h2>
            <a href="mailto:support@karanshop.example">support@karanshop.example</a>
            <p>Questions about an order? Contact our support team.</p>
        </div>
    </div>
    <div class="footer-bottom">
        <span>© 2026 Karan Shop · AJT college project</span>
        <span>Thoughtful finds · Simple demo checkout</span>
    </div>
</footer>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=20261126-2" defer></script>
</body>
</html>
