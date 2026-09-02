{{ TEXT = BLOCK }}
{{ corp_company_id = user.settings.corp.company_id || 0 }}
{{ IF !corp_company_id && user.partner_id > 0 && user.id(user.partner_id).settings.corp.is_company }}
{{ corp_company_id = user.partner_id }}
{{ END }}
{{ corp_company_name = corp_company_id ? ( user.id(corp_company_id).full_name || '—' ) : '' }}
{{ corp_fund_emp = 0 }}
{{ corp_debit_emp = 0 }}
{{ corp_debit_svc = 0 }}
{{ IF event_name == "PAYMENT" }}
{{ m_corp_fund = pay.comment.comment.match('^corp seat funding emp:(\d+)$') }}
{{ IF m_corp_fund }}
{{ corp_fund_emp = m_corp_fund.0 }}
{{ END }}
{{ m_corp_debit = pay.comment.comment.match('^emp:(\d+) svc:(\d+)') }}
{{ IF m_corp_debit }}
{{ corp_debit_emp = m_corp_debit.0 }}
{{ corp_debit_svc = m_corp_debit.1 }}
{{ END }}
{{ END }}
{{ IF event_name == "REGISTERED" }}
🆕 <b>Новый пользователь</b>

📛 {{ ( user.full_name || '—' ) | html }}
{{ IF user.email }}
📧 {{ user.email | html }}
{{ END }}
{{ IF user.settings.telegram.login }}
✈️ @{{ user.settings.telegram.login }}
{{ END }}
📍 Источник: {{ IF user.settings.telegram.chat_id }}✈️ Telegram{{ ELSIF user.email }}🌐 Сайт{{ ELSE }}❔ неизвестно{{ END }}{{ IF user.partner_id > 0 }} · 🤝 реферал{{ END }}
🆔 US_ID: #uid_{{ user.id }}{{ IF user.settings.telegram.chat_id }} | TG_ID: #id_{{ user.settings.telegram.chat_id }}{{ END }}
{{ IF user.settings.ip }}
🌐 IP: <code>{{ user.settings.ip }}</code>
{{ END }}
{{ IF user.created }}
🕓 Регистрация: {{ user.created }}
{{ END }}
{{ IF user.partner_id > 0 }}

🤝 <b>Пригласил:</b>
📛 {{ ( user.id(user.partner_id).full_name || '—' ) | html }}
{{ IF user.id(user.partner_id).email }}
📧 {{ user.id(user.partner_id).email | html }}
{{ END }}
{{ IF user.id(user.partner_id).settings.telegram.login }}
✈️ @{{ user.id(user.partner_id).settings.telegram.login }}
{{ END }}
🆔 US_ID: #uid_{{ user.partner_id }}
{{ END }}
{{ END }}
{{ IF event_name == "CREATE" }}
🆕 <b>Создана услуга</b>

📦 {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
📅 Создана: {{ us.created }}
📅 Действует до: {{ us.expire }}
{{ IF us.wd && us.wd.total > 0 }}
💳 Списано: {{ us.wd.total }} ₽
{{ ELSE }}
🎁 Бесплатно / триал
{{ END }}
💲 Цена тарифа: {{ us.service.cost }} ₽
{{ IF corp_company_id }}
🏢 Корп-место · компания: {{ corp_company_name | html }} (#uid_{{ corp_company_id }})
💼 Платит компания со своего кошелька; баланс сотрудника — служебный, не деньги.
{{ ELSIF user.has_payments == 0 }}
🌟 <b>Первый клиент</b> (оплат ещё не было)
{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "ACTIVATE" }}
✅ <b>Активирована услуга</b>

📦 {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
{{ IF us.is_paid }}
💳 Активирована оплатой
{{ ELSE }}
🤝 Без оплаты (кредит / ручное / триал)
{{ END }}
📅 Действует до: {{ us.expire }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "PAYMENT" && corp_fund_emp }}
🏢 <b>Корп-место · служебная проводка</b>

⚙️ Это НЕ поступление денег. Техкредит на счёт сотрудника, чтобы SHM смог активировать услугу — он же будет съеден списаниями за услугу.
💵 Зачислено сотруднику: {{ pay.money }} ₽
🧾 Проводка #{{ pay.id }}
{{ IF corp_company_id }}
🏢 Компания: {{ corp_company_name | html }} (#uid_{{ corp_company_id }})
{{ END }}
ℹ️ Реальные деньги спишутся с кошелька компании — отдельным сообщением.
{{ END }}
{{ IF event_name == "PAYMENT" && corp_debit_emp }}
🏢 <b>Списание с корп-кошелька</b>

💸 Сумма: {{ 0 - pay.money }} ₽ (реальные деньги компании)
👤 За место сотрудника: {{ ( user.id(corp_debit_emp).full_name || '—' ) | html }} (#uid_{{ corp_debit_emp }})
{{ IF corp_debit_svc }}
📦 Тариф: #{{ corp_debit_svc }}
{{ END }}
🧾 Проводка #{{ pay.id }}
💰 Кошелёк компании: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "PAYMENT" && pay.money < 0 && !corp_debit_emp }}
↩️ <b>Возврат платежа</b>

💸 Списано с баланса: <b>{{ pay.money }} ₽</b>
🏦 Способ: {{ ( pay.pay_system_id || '—' ) | html }}
🧾 Проводка #{{ pay.id }}
💰 Баланс после: {{ user.balance }} ₽

Деньги вернулись плательщику, услуга снята.
{{ END }}
{{ IF event_name == "PAYMENT" && pay.money == 0 }}
⌛️ <b>Платёжная ссылка отменена</b>

Клиент не завершил оплату — провайдер закрыл транзакцию.
🏦 Способ: {{ ( pay.pay_system_id || '—' ) | html }}
🧾 Отметка #{{ pay.id }}
💰 Баланс: {{ user.balance }} ₽

Деньги не списывались, действий не требуется.
{{ END }}
{{ IF event_name == "PAYMENT" && pay.money > 0 && !corp_fund_emp }}
💰 <b>Оплата получена</b>

💵 Сумма: {{ pay.money }} ₽
🏦 Способ: {{ ( config.pay_systems.${pay.pay_system_id}.name || pay.pay_system_id || '—' ) | html }}
{{ IF pay.pay_system_id == "telegram_bot" && pay.comment.currency == "XTR" }}
⭐️ Telegram Stars
{{ END }}
🧾 Платёж #{{ pay.id }}
{{ IF us.name }}
📦 Тариф: {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
{{ END }}
💰 Баланс после: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "BLOCK" }}
⛔️ <b>Ключ заблокирован</b>

📦 {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
{{ IF us.has_expired }}
⏰ Вероятно: истёк срок ({{ us.expire }})
{{ ELSIF user.balance < us.service.cost }}
💸 Вероятно: не хватило средств (нужно ~{{ us.service.cost }} ₽)
{{ ELSE }}
🛠 Вероятно: ручная / системная блокировка
{{ END }}
💰 Баланс: {{ user.balance }} ₽{{ IF user.credit > 0 }} | кредит: {{ user.credit }} ₽{{ END }}
🔁 Автопродление: {{ IF us.auto_bill }}вкл{{ ELSE }}выкл{{ END }}
{{ END }}
{{ IF event_name == "REMOVE" }}
❌ <b>Ключ удалён</b>

📦 {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
🗓 Срок жизни: {{ us.created }} → {{ us.expire }}
{{ IF us.status_before }}
↩️ Последний статус: {{ us.status_before | html }}
{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "PROLONGATE" }}
🔄 <b>Ключ продлён</b>

📦 {{ us.name | html }} (USI: #HQVPN_{{ us.id }})
📅 Новый срок до: {{ us.expire }}
{{ IF us.wd }}
💳 Списано: {{ us.wd.total }} ₽{{ IF us.wd.months }} за {{ us.wd.months }} мес.{{ END }}
{{ IF us.wd.bonus > 0 }}
🎁 в т.ч. бонусами: {{ us.wd.bonus }} ₽
{{ END }}
{{ IF us.wd.discount > 0 }}
🏷 скидка: {{ us.wd.discount }} ₽
{{ END }}
{{ END }}
🔁 {{ IF us.auto_bill }}автопродление{{ ELSE }}ручное продление{{ END }}
{{ IF corp_company_id }}
🏢 Корп-место · оплачено из буфера, выданного компанией {{ corp_company_name | html }}
{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "BONUS" }}
🎁 <b>Начислен бонус</b>

💵 Сумма: {{ bonus.amount }} ₽
{{ IF bonus.comment.from_user_id }}
🤝 Реферальный{{ IF bonus.comment.percent }} ({{ bonus.comment.percent }}%){{ END }} от: {{ ( user.id(bonus.comment.from_user_id).full_name || bonus.comment.from_user_id ) | html }}
{{ ELSIF bonus.comment.comment }}
📝 Причина: {{ bonus.comment.comment | html }}
{{ ELSE }}
🎯 Промо / акция
{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "AUTOPAY_ON" }}
🔄 <b>Автоплатёж подключён</b>

💵 Сумма: {{ task.settings.amount }} ₽{{ IF task.settings.interval_code == 1 }} / день{{ ELSIF task.settings.interval_code == 2 }} / неделя{{ ELSIF task.settings.interval_code == 3 }} / месяц{{ ELSIF task.settings.interval_code == 4 }} / год{{ END }}
{{ IF task.settings.next_charge_text }}
📅 Следующее списание: {{ task.settings.next_charge_text }}
{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "AUTOPAY_OFF" }}
🚫 <b>Автоплатёж отключён</b>

{{ IF task.settings.charges_count }}
🔢 Списаний прошло: {{ task.settings.charges_count }}
{{ END }}
💸 Удержания не было{{ IF task.settings.charges_count && task.settings.charges_count > 1 }} — со второго списания отмена бесплатна{{ ELSE }} — списаний не было{{ END }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "AUTOPAY_FEE" }}
✂️ <b>Удержана комиссия за отказ от автоплатежа</b>

💵 Удержано: {{ task.settings.fee }} ₽ ({{ task.settings.fee_percent }}% от {{ task.settings.charge_amount }} ₽)
🔢 Списаний прошло: {{ task.settings.charges_count }}
💰 Баланс: {{ user.balance }} ₽
{{ END }}
{{ IF event_name == "AUTOPAY_BONUS_ON" }}
🎁 <b>Бонусные лимиты автоплатежа включены</b>

📱 +{{ task.settings.hwid_extra }} устройств{{ IF task.settings.traffic_extra_gb }} · 📶 +{{ task.settings.traffic_extra_gb }} ГБ{{ END }}
{{ END }}
{{ IF event_name == "AUTOPAY_BONUS_OFF" }}
↩️ <b>Бонусные лимиты автоплатежа сняты</b>

📱 Вернулись базовые лимиты тарифа
{{ END }}
{{ IF event_name != "REGISTERED" }}
━━━━━━━━━━
📛 {{ ( user.full_name || '—' ) | html }}{{ IF user.email }} | 📧 {{ user.email | html }}{{ END }}
🆔 US_ID: #uid_{{ user.id }}{{ IF user.settings.telegram.login }} | ✈️ @{{ user.settings.telegram.login }}{{ END }}{{ IF user.settings.telegram.chat_id }} | TG_ID: #id_{{ user.settings.telegram.chat_id }}{{ END }}
{{ IF corp_company_id && corp_company_id != user.id }}
🏢 Компания: {{ corp_company_name | html }} (#uid_{{ corp_company_id }})
{{ END }}
{{ END }}
{{ END }}
{{
  toJson({
    text = TEXT
    parse_mode = 'HTML'
    disable_web_page_preview = 'True'
    chat_id = -1001965226181
    message_thread_id = 28953
  })
}}
