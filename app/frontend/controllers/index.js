// Start Stimulus and register each controller under the name used in data-controller.
import { Application } from '@hotwired/stimulus'
import DialogController from './dialog_controller'
import MessageController from './message_controller'

const application = Application.start()

application.register('dialog', DialogController)
application.register('message', MessageController)
