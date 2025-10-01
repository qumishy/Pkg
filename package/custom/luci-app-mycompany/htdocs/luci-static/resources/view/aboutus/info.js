'use strict';
return L.view.extend({
	load: function() {
		return L.resolveDefault(fs.read('/www/aboutus.html'), '');
	},
	render: function(content) {
		var view = E('div', {
			'class': 'cbi-section'
		}, [
			E('div', {
				'class': 'cbi-section-descr'
			}, _('About شركتي')),
			E('div', {
				'style': 'padding: 20px; text-align: center;'
			}, [
				E('h2', _('Welcome to شركتي')),
				E('p', _('We are a leading provider of networking solutions.')),
				E('p', _('Contact us: info@mycompany.com')),
				E('p', _('Phone: 0123456789')),
				E('p', _('Thank you for using our custom firmware!'))
			])
		]);
		return view;
	},
	handleSave: null,
	handleReset: null
});
