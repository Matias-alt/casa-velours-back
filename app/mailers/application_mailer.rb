class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "pedidos@casavelours.cl")
  layout "mailer"
end
