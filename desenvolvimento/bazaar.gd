extends RefCounted
const ITEMS=["Erva","Minério","Elixir","Fruto","Erva rara","Jade","Pílula de Qi","Pílula de vigor","Purificador"]
const COINS=["Pedra","Jade","Espírito","Celestial","Imortal"]
static func currency(n):
	var k=0
	var parts=[]
	while n>0 and k<5:
		if n%100:parts.push_front(str(n%100)+" "+COINS[k])
		n=n/100
		k+=1
	return "0 Pedra" if parts.is_empty() else " • ".join(parts)
static func amount(p,i):
	var d=p.life
	return [d.herb,p.ore,d.pills,d.soul.fruit,d.jade.rare,d.jade.jade,d.jade.doses[0],d.jade.doses[1],d.jade.doses[2]][i]
static func change(p,i,n):
	var d=p.life
	match i:
		0:d.herb+=n
		1:
			p.ore+=n
			d.ore=p.ore
		2:d.pills+=n
		3:d.soul.fruit+=n
		4:d.jade.rare+=n
		5:d.jade.jade+=n
		_:d.jade.doses[i-6]+=n
static func post(p,i,price,buying):
	if p.has("listing") or price<2 or price>10000 or i<0 or i>=ITEMS.size():return false
	if buying:
		if p.coin<price:return false
		p.coin-=price
	else:
		if amount(p,i)<1:return false
		change(p,i,-1)
	p.listing={"token":Crypto.new().generate_random_bytes(12).hex_encode(),"item":i,"price":price,"buy":buying}
	return true
static func counter(p,ad,price):
	if ad.is_empty() or ad.has("reply") or price==ad.price:return false
	if not post(p,ad.item,price,not ad.buy):return false
	p.listing.reply=ad.token
	return true
static func cancel(p):
	if not p.has("listing"):return false
	var ad=p.listing
	if ad.buy:p.coin+=ad.price
	else:change(p,ad.item,1)
	p.erase("listing")
	return true
static func exchange(owner,taker,token):
	if not owner.has("listing") or owner.listing.token!=token:return false
	var ad=owner.listing
	if ad.has("reply"):
		var initial=taker.get("listing",{})
		if initial.get("token")!=ad.reply or initial.buy==ad.buy or initial.item!=ad.item:return false
		# Release only the matching reservation in the working copy.
		cancel(taker)
	var buyer=owner if ad.buy else taker
	var seller=taker if ad.buy else owner
	if ad.buy:
		if amount(seller,ad.item)<1:return false
		change(seller,ad.item,-1)
	else:
		if buyer.coin<ad.price:return false
		buyer.coin-=ad.price
	var tax=ceili(ad.price*.05)
	change(buyer,ad.item,1)
	seller.coin+=ad.price-tax
	buyer.sales.push_front("Compra • %s por %d"%[ITEMS[ad.item],ad.price])
	seller.sales.push_front("Venda • %s +%d • taxa %d"%[ITEMS[ad.item],ad.price-tax,tax])
	for p in [buyer,seller]:
		if p.sales.size()>12:p.sales.pop_back()
		p.life.coin=p.coin
	owner.erase("listing")
	return true
