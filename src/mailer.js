// Fake mailer: records the email in the welcome_emails table instead of sending it.

function sendWelcomeEmail(db, tenantId, userId, toEmail) {
  db.prepare('INSERT INTO welcome_emails (tenant_id, user_id, to_email) VALUES (?, ?, ?)')
    .run(tenantId, userId, toEmail);
  console.log(`[mailer] welcome email -> ${toEmail}`);
}

module.exports = { sendWelcomeEmail };
