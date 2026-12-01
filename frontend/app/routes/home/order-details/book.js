import ENV from 'frontend/config/environment';
import MaybeAuthenticatedRoute from 'frontend/mixins/maybe-authenticated-route';
import request from 'ic-ajax';
import $ from 'jquery';

export default MaybeAuthenticatedRoute.extend({
  actions: {
    getBookDetails: function(id) {
//      Enable this??
//      if (window.dataLayer) {
//        window.dataLayer.push({
//          'event' : 'GAEvent',
//          'eventCategory' : 'Click',
//          'eventAction' : 'Get Book Details ID',
//          'eventLabel' : id,
//          'eventValue' : null
//        });
//      }
      let applicationController = this.controllerFor('application');

      applicationController.set('orderDetailsBook.bookTitle', null);
      applicationController.set('orderDetailsBook.authors', null);
      applicationController.set('orderDetailsBook.publicationYear', null);
      applicationController.set('orderDetailsBook.isbn', null);
      applicationController.set('orderDetailsBook.resolvedISBN', null);
      applicationController.set('orderDetailsBook.resolvedISBNSource', null);
      $("body").addClass("loading");

      request(ENV.APP.serviceUrl + '/libris/' + id).then((data) => {
        if (data.error) {
            console.log(["Error fetching book details1", data.error]);
          this.controllerFor('home.order-details.book').set('error', true);
        }
        else {
          applicationController.set('orderDetailsBook.bookTitle', data.title);
          applicationController.set('orderDetailsBook.authors', data.authors);
          applicationController.set('orderDetailsBook.publicationYear', data.pubyear);
          applicationController.set('orderDetailsBook.isbn', data.isbn);
          applicationController.set('orderDetailsBook.resolvedISBN', data.isbn);
          applicationController.set('orderDetailsBook.resolvedISBNSource', 'libris');
          this.controllerFor('home.order-details.book').set('error', false);
        }
      }, () => {
        this.controllerFor('home.order-details.book').set('error', true);
    }).finally(() => {
      $("body").removeClass("loading");
    });
    }
  }
});
