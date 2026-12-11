module ApplicationHelper
  # URL of the React storefront (frontend-shop) — this is where sign-in and
  # registration now happen; Spring Boot is the identity source of truth
  # and Rails has no login routes of its own. Configurable via
  # SHOP_FRONTEND_URL.
  def shop_frontend_url
    ENV.fetch("SHOP_FRONTEND_URL", "http://localhost:5174")
  end
end
